defmodule FreenetEx.Client do
  @moduledoc """
  A connection to a Freenet node's WebSocket client API.

  One process holds one WebSocket to the node and serializes requests over it.
  Start it under your own supervision tree:

      children = [
        {FreenetEx.Client, url: "ws://127.0.0.1:7509/v1/contract/command", name: MyNode}
      ]

  ## Why requests are serialized

  The node's responses carry no request identifier — nothing on the wire says
  *which* request a `HostResponse` answers. The TypeScript SDK settles the Nth
  pending `get()` with the Nth `GetResponse`, so concurrent requests are
  delivered to the wrong caller. This module keeps the same FIFO ordering (it is
  the only thing the protocol offers) but does two things the SDK does not:

    * requests are queued inside one process, so ordering cannot be perturbed by
      callers issuing them concurrently;
    * a request that times out leaves a **tombstone** in the queue, so the
      response that eventually arrives is discarded instead of being handed to
      the next caller.

  The second point is the difference between "a timeout is a timeout here" and
  "a timeout silently corrupts every later response".

  ## The API is privileged

  Anything that can reach the node's port can read and write contract state,
  drive delegates and use its key material. There is no per-connection
  authentication. Keep the node on loopback (its default) and treat the URL as
  you would an SSH destination.
  """

  use GenServer

  alias FreenetEx.Wire.ClientRequest.ClientRequest
  alias FreenetEx.Wire.ClientRequest.ContractInstanceId
  alias FreenetEx.Wire.ClientRequest.ContractKey
  alias FreenetEx.Wire.ClientRequest.ContractRequest
  alias FreenetEx.Wire.ClientRequest.Get
  alias FreenetEx.Wire.HostResponse.GetResponse

  # Note: `FreenetEx.Wire.HostResponse` is a *namespace*, and the root table is
  # `FreenetEx.Wire.HostResponse.HostResponse`. Aliasing the namespace under the
  # short name shadows the table and produces "module not available" at compile
  # time rather than a clear error.
  alias FreenetEx.Wire.HostResponse.HostResponse, as: WireResponse

  require Logger

  @default_url "ws://127.0.0.1:7509/v1/contract/command"
  @default_timeout 30_000

  @typedoc "A client process name or pid."
  @type client :: GenServer.server()

  # A queued request. `from` is nil once the request has timed out: the slot
  # stays in the queue so that FIFO alignment survives, but nothing is replied to.
  defmodule Pending do
    @moduledoc false
    # `key` is what the response will be matched on: `{:instance, binary}` when the
    # request names a contract, or `:none` when it does not (and as a wildcard
    # fallback for frames whose identity we could not read).
    defstruct [:from, :ref, :timer, :key]
  end

  @doc """
  Start a client.

  ## Options

    * `:url` — the node's command WebSocket. Defaults to `#{@default_url}`.
    * `:timeout` — per-request timeout in milliseconds. Defaults to `30_000`,
      matching the TypeScript SDK.
    * `:name` — optional registered name.

  """
  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []) do
    {name, opts} = Keyword.pop(opts, :name)

    if name do
      GenServer.start_link(__MODULE__, opts, name: name)
    else
      GenServer.start_link(__MODULE__, opts)
    end
  end

  @doc false
  def child_spec(opts) do
    %{id: Keyword.get(opts, :name, __MODULE__), start: {__MODULE__, :start_link, [opts]}}
  end

  @doc """
  Fetch a contract's state.

  `key` may be a 32-byte contract instance id (binary) or a
  `FreenetEx.Wire.ClientRequest.ContractKey`.

  Returns `{:ok, %GetResponse{}}` when the node has the contract and
  `{:error, :not_found}` when it does not.

  ## A negative result is a network lookup, not a local miss

  `:not_found` means *this node does not have it*. The node does not answer that
  from local state: it runs a retry loop across the network before giving up,
  which took **5-8 seconds** against a live node when measured. Requests
  therefore need a timeout in tens of seconds, which is why the default is 30 s.
  A caller that sets 3 s will see `:timeout` for every negative result and
  conclude the client is broken.

  ## Options

    * `:fetch_contract` — ask for the contract's WASM as well. Default `false`.
    * `:subscribe` — subscribe to subsequent updates. Default `false`.
    * `:blocking_subscribe` — keep the subscriber pinned on the network.
      Default `false`.
    * `:timeout` — override the client's request timeout for this call.

  """
  @spec get(client(), binary() | struct(), keyword()) ::
          {:ok, struct()} | {:error, :not_found} | {:error, term()}
  def get(client, key, opts \\ []) do
    frame = %ClientRequest{
      client_request:
        {:ContractRequest,
         %ContractRequest{
           contract_request:
             {:Get,
              %Get{
                key: contract_key(key),
                fetch_contract: Keyword.get(opts, :fetch_contract, false),
                subscribe: Keyword.get(opts, :subscribe, false),
                blocking_subscribe: Keyword.get(opts, :blocking_subscribe, false)
              }}
         }}
    }

    with {:ok, response} <- request(client, frame, opts) do
      case response.response do
        {:ContractResponse, %{contract_response: {_variant, %GetResponse{} = get}}} ->
          {:ok, get}

        {:ContractResponse, %{contract_response: {:NotFound, _}}} ->
          {:error, :not_found}

        other ->
          {:error, {:unexpected_response, other}}
      end
    end
  end

  ## Callbacks

  @doc """
  Send an arbitrary `ClientRequest` and return the decoded `HostResponse`.

  The escape hatch for frames this module does not wrap yet. `frame` may be a
  `%FreenetEx.Wire.ClientRequest.ClientRequest{}` or an already-encoded binary.
  """
  @spec request(client(), struct() | binary(), keyword()) :: {:ok, struct()} | {:error, term()}
  def request(client, frame, opts \\ []) do
    timeout = Keyword.get(opts, :timeout)

    call_timeout =
      case timeout do
        nil -> @default_timeout + 5_000
        t -> t + 5_000
      end

    GenServer.call(client, {:request, frame, timeout}, call_timeout)
  end

  @impl true
  def init(opts) do
    url = Keyword.get(opts, :url, @default_url)

    with {:ok, conn, stream} <- connect(url) do
      {:ok,
       %{
         url: url,
         conn: conn,
         stream: stream,
         timeout: Keyword.get(opts, :timeout, @default_timeout),
         pending: :queue.new()
       }}
    end
  end

  @impl true
  def handle_call({:request, frame, timeout_override}, from, state) do
    case encode(frame) do
      {:ok, binary} ->
        timeout = timeout_override || state.timeout
        ref = make_ref()
        timer = Process.send_after(self(), {:request_timeout, ref}, timeout)

        pending =
          :queue.in(%Pending{from: from, ref: ref, timer: timer, key: request_key(frame)}, state.pending)

        case :gun.ws_send(state.conn, state.stream, {:binary, binary}) do
          :ok ->
            {:noreply, %{state | pending: pending}}

          {:error, reason} ->
            Process.cancel_timer(timer)
            {:reply, {:error, {:send_failed, reason}}, state}
        end

      {:error, reason} ->
        {:reply, {:error, reason}, state}
    end
  end

  @impl true
  def handle_info({:gun_ws, conn, stream, {:binary, data}}, %{conn: conn, stream: stream} = state) do
    {:noreply, settle(data, state)}
  end

  def handle_info({:gun_ws, _conn, _stream, {:text, text}}, state) do
    # Binary frames carry the contract; a text frame is worth logging rather
    # than letting it desynchronise the queue.
    ## Internals

    Logger.warning("FreenetEx.Client: unexpected text frame #{inspect(text, limit: 5)}")
    {:noreply, state}
  end

  def handle_info({:request_timeout, ref}, state) do
    pending = expire(state.pending, ref)
    {:noreply, %{state | pending: pending}}
  end

  def handle_info({:gun_down, conn, _proto, reason, _killed}, %{conn: conn} = state) do
    fail_all(state, {:connection_lost, reason})
    {:stop, {:connection_lost, reason}, %{state | pending: :queue.new()}}
  end

  def handle_info({:gun_error, _conn, _stream, reason}, state) do
    fail_all(state, {:send_failed, reason})
    {:stop, {:gun_error, reason}, state}
  end

  def handle_info(_other, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, %{conn: conn}) do
    :gun.close(conn)
    :ok
  end

  defp connect(url) do
    uri = URI.parse(url)
    host = uri.host || "127.0.0.1"
    port = uri.port || 7509
    path = uri.path || "/v1/contract/command"
    transport = if uri.scheme in ["wss", "https"], do: :tls, else: :tcp

    case :gun.open(String.to_charlist(host), port, %{protocols: [:http], transport: transport}) do
      {:ok, conn} ->
        case :gun.await_up(conn, 10_000) do
          {:ok, _} ->
            stream = :gun.ws_upgrade(conn, String.to_charlist(path))

            receive do
              {:gun_upgrade, ^conn, ^stream, _protocols, _headers} ->
                {:ok, conn, stream}

              {:gun_response, ^conn, ^stream, _fin, status, headers} ->
                {:error, {:upgrade_refused, status, headers}}

              {:gun_error, ^conn, reason} ->
                {:error, {:upgrade_failed, reason}}
            after
              10_000 -> {:error, :upgrade_timeout}
            end

          {:error, reason} ->
            {:error, {:connect_failed, reason}}
        end

      {:error, reason} ->
        {:error, {:connect_failed, reason}}
    end
  end

  defp encode(%ClientRequest{} = frame) do
    case ClientRequest.encode(frame) do
      {:ok, binary} -> {:ok, binary}
      {:error, reason} -> {:error, {:encode_failed, reason}}
    end
  end

  defp encode(binary) when is_binary(binary), do: {:ok, binary}

  # Correlate on identity, not position. The node answers concurrent requests in
  # *completion* order, so the Nth response is not the Nth request's: a slower
  # request issued first can be answered after a faster one issued second. See
  # docs/DESIGN.md ("Responses can arrive out of order").
  #
  # Preference order:
  #   1. an entry whose key matches the response's key exactly;
  #   2. an entry with key `:none` — a request whose identity we could not read
  #      (a raw binary frame), or a keyless response such as `Ok`.
  # Anything else is an orphan, and is dropped rather than handed to a caller.
  defp settle(data, state) do
    case decode(data) do
      {:ok, response} -> deliver(response, byte_size(data), state)
      {:error, reason} -> fail_oldest(state, reason)
    end
  end

  defp deliver(response, size, %{pending: pending} = state) do
    key = response_key(response)

    case take_matching(pending, key) do
      {nil, _rest} ->
        Logger.warning(
          "FreenetEx.Client: response matched no pending request " <>
            "(key=#{inspect(key)}, #{size} bytes); discarding"
        )

        state

      {%Pending{from: from, timer: timer}, rest} ->
        cancel(timer)
        if from, do: GenServer.reply(from, {:ok, response})
        %{state | pending: rest}
    end
  end

  # Undecodable: we cannot know which request it belonged to, so fail the oldest
  # entry rather than leave a caller hanging until its timeout.
  defp fail_oldest(%{pending: pending} = state, reason) do
    case :queue.out(pending) do
      {{:value, %Pending{from: from, timer: timer}}, rest} ->
        cancel(timer)
        if from, do: GenServer.reply(from, {:error, reason})
        %{state | pending: rest}

      {:empty, _} ->
        Logger.warning("FreenetEx.Client: undecodable frame #{inspect(reason)}; discarding")
        state
    end
  end

  defp take_matching(pending, key) do
    entries = :queue.to_list(pending)

    index =
      case key do
        :none -> Enum.find_index(entries, &(&1.key == :none))
        exact -> Enum.find_index(entries, &(&1.key == exact))
      end

    # A response we can identify may still belong to a request whose key we could
    # not read (a raw binary frame), so fall back to those.
    index =
      index ||
        case key do
          :none -> nil
          _ -> Enum.find_index(entries, &(&1.key == :none))
        end

    case index do
      nil ->
        {nil, pending}

      i ->
        {entry, rest} = List.pop_at(entries, i)
        {entry, :queue.from_list(rest)}
    end
  end

  ## Correlation keys

  defp request_key(%ClientRequest{client_request: {:ContractRequest, %{contract_request: {_variant, body}}}}) do
    case Map.get(body, :key) do
      %{} = key -> bytes_key(instance_bytes(Map.get(key, :instance)))
      _ -> :none
    end
  end

  defp request_key(_frame), do: :none

  # NotFound carries instance_id; every contract response carries key.instance.
  defp response_key(%WireResponse{response: {:ContractResponse, %{contract_response: {_variant, body}}}})
       when is_map(body) do
    cond do
      Map.has_key?(body, :instance_id) -> bytes_key(instance_bytes(Map.get(body, :instance_id)))
      Map.has_key?(body, :key) -> bytes_key(instance_bytes(Map.get(body, :key)))
      true -> :none
    end
  end

  defp response_key(_response), do: :none

  defp instance_bytes(%{} = holder) do
    holder |> Map.get(:instance, holder) |> Map.get(:data)
  rescue
    _ -> nil
  end

  defp instance_bytes(_other), do: nil

  defp bytes_key(nil), do: :none
  defp bytes_key([]), do: :none
  defp bytes_key(bytes) when is_list(bytes), do: {:instance, :erlang.list_to_binary(bytes)}
  defp bytes_key(bytes) when is_binary(bytes), do: {:instance, bytes}
  defp bytes_key(_other), do: :none

  defp decode(data) do
    case WireResponse.decode(data) do
      {:ok, response} -> {:ok, response}
      {:error, {:malformed_buffer, e}} -> {:error, {:decode_failed, Exception.message(e)}}
    end
  end

  # Reply to the caller with a timeout and leave a tombstone in the slot, so the
  # response that eventually arrives is dropped rather than misdelivered.
  defp expire(pending, ref) do
    pending
    |> :queue.to_list()
    |> Enum.map(fn
      %Pending{ref: ^ref, from: from} = entry ->
        if from, do: GenServer.reply(from, {:error, :timeout})
        %{entry | from: nil, timer: nil}

      other ->
        other
    end)
    |> :queue.from_list()
  end

  defp fail_all(state, reason) do
    state.pending
    |> :queue.to_list()
    |> Enum.each(fn
      %Pending{from: from, timer: timer} ->
        cancel(timer)
        if from, do: GenServer.reply(from, {:error, reason})

      _ ->
        :ok
    end)
  end

  defp cancel(nil), do: :ok
  defp cancel(timer), do: Process.cancel_timer(timer)

  defp contract_key(%ContractKey{} = key), do: key

  defp contract_key(instance) when is_binary(instance) and byte_size(instance) == 32 do
    %ContractKey{instance: %ContractInstanceId{data: FreenetEx.bin_to_wire(instance)}, code: nil}
  end

  defp contract_key(other) do
    raise ArgumentError,
          "expected a 32-byte contract instance id or a ContractKey, got: #{inspect(other)}"
  end
end
