defmodule FreenetEx.Client do
  @moduledoc """
  A connection to a Freenet node's WebSocket client API.

  One process holds one WebSocket. Start it under your own supervision tree:

      children = [{FreenetEx.Client, name: MyNode}]

  ## Why requests are correlated, not queued positionally

  Responses carry no request identifier, and the node answers concurrent requests
  in *completion* order — a slow request issued first can be answered after a fast
  one issued second. So a response is matched to a pending request by the identity
  it already carries (`NotFound.instance_id`, `key.instance` on `GetResponse` or
  `PutResponse`), never by arrival order. A response that matches nothing is
  logged and discarded; it is never handed to a caller.

  A request that times out leaves a tombstone: the slot stays so its late response
  is consumed rather than misdelivered, but the caller has already been told.

  ## The node's API is privileged

  Anything that can reach the node's port can read and write contract state, drive
  delegates and use its key material. There is no per-connection authentication.
  The node binds loopback by default; keep it that way.
  """

  use GenServer

  alias FreenetEx.ContractKey
  alias FreenetEx.Error
  alias FreenetEx.GetResponse
  alias FreenetEx.NotFound
  alias FreenetEx.PutResponse
  alias FreenetEx.Wire.ClientRequest
  alias FreenetEx.Wire.HostResponse

  require Logger

  @default_url "ws://127.0.0.1:7509/v1/contract/command"
  @default_timeout 30_000

  @typedoc "A client process name or pid."
  @type client :: GenServer.server()

  @typedoc "What a response is matched on. `:none` matches by position only."
  @type correlation :: {:instance, <<_::256>>} | :none

  defmodule Pending do
    @moduledoc false
    @enforce_keys [:from, :ref, :timer, :correlation]
    defstruct [:from, :ref, :timer, :correlation]
  end

  @doc """
  Start a client.

  ## Options

    * `:url` — the node's command WebSocket. Defaults to `#{@default_url}`.
    * `:timeout` — per-request timeout in milliseconds. Default `30_000`, because
      a negative `Get` is a multi-second network lookup rather than a local miss.
    * `:name` — optional registered name.

  """
  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []) do
    {name, opts} = Keyword.pop(opts, :name)

    case name do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  @doc false
  def child_spec(opts) do
    %{id: Keyword.get(opts, :name, __MODULE__), start: {__MODULE__, :start_link, [opts]}}
  end

  @doc """
  Fetch a contract's state.

  `key` may be a `FreenetEx.ContractKey` or a bare 32-byte instance id.

  Returns `{:ok, %FreenetEx.GetResponse{}}` when the node has the contract, and
  `{:error, :not_found}` when it does not.

  ## A negative result is a network lookup

  `:not_found` means *this node does not have it*, and the node establishes that by
  retrying across peers — measured at 5-8 seconds against a live node, longer when
  it is busy. Timeouts belong in tens of seconds; the default is 30 s.

  ## Options

    * `:fetch_contract` — ask for the contract's WASM too. Default `false`.
    * `:subscribe` — subscribe to later updates. Default `false`.
    * `:blocking_subscribe` — keep the subscriber pinned on the network.
      Default `false`.
    * `:timeout` — override the client's timeout for this call.

  """
  @spec get(client(), ContractKey.t() | binary(), keyword()) ::
          {:ok, GetResponse.t()} | {:error, :not_found} | {:error, term()}
  def get(client, key, opts \\ []) do
    with {:ok, key} <- ContractKey.fetch(key),
         {:ok, frame} <- ClientRequest.get_frame(key, opts),
         {:ok, response} <- call(client, frame, {:instance, key.instance}, opts) do
      interpret(response)
    end
  end

  ## Callbacks

  @doc """
  Send an already-encoded frame and return the decoded response.

  The escape hatch for frames this module does not wrap yet. `frame` is a binary
  from `FreenetEx.Wire.ClientRequest` or your own codec call.

  The frame is opaque here, so its response can only be matched by position — use
  `get/3` (or another wrapper that knows the contract) when you need reliable
  correlation under concurrency.
  """
  @spec request(client(), binary(), keyword()) :: {:ok, FreenetEx.response()} | {:error, term()}
  def request(client, frame, opts \\ []) when is_binary(frame) do
    call(client, frame, :none, opts)
  end

  defp interpret(%GetResponse{} = response), do: {:ok, response}
  defp interpret(%NotFound{}), do: {:error, :not_found}
  defp interpret(%Error{message: message}), do: {:error, {:host_error, message}}
  defp interpret(other), do: {:error, {:unexpected_response, other}}

  defp call(client, frame, correlation, opts) do
    timeout = Keyword.get(opts, :timeout)

    GenServer.call(client, {:request, frame, correlation, timeout}, call_timeout(timeout))
  end

  defp call_timeout(nil), do: @default_timeout + 5_000
  defp call_timeout(timeout) when is_integer(timeout), do: timeout + 5_000

  @impl true
  def init(opts) do
    url = Keyword.get(opts, :url, @default_url)

    case connect(url) do
      {:ok, conn, stream} ->
        {:ok,
         %{
           conn: conn,
           stream: stream,
           timeout: Keyword.get(opts, :timeout, @default_timeout),
           pending: :queue.new()
         }}

      {:error, reason} ->
        {:stop, reason}
    end
  end

  @impl true
  def handle_call({:request, frame, correlation, timeout}, from, state) do
    timeout = timeout || state.timeout
    ref = make_ref()
    timer = Process.send_after(self(), {:request_timeout, ref}, timeout)

    pending =
      :queue.in(
        %Pending{from: from, ref: ref, timer: timer, correlation: correlation},
        state.pending
      )

    case :gun.ws_send(state.conn, state.stream, {:binary, frame}) do
      ## Connection
      :ok ->
        {:noreply, %{state | pending: pending}}

      {:error, reason} ->
        cancel(timer)
        {:reply, {:error, {:send_failed, reason}}, state}
    end
  end

  @impl true
  def handle_info({:gun_ws, conn, stream, {:binary, data}}, %{conn: conn, stream: stream} = state) do
    {:noreply, settle(data, state)}
  end

  def handle_info({:gun_ws, _conn, _stream, {:text, text}}, state) do
    # Binary frames carry the contract; a text frame should not silently
    # desynchronise the queue, so it is reported rather than ignored.
    Logger.warning("FreenetEx.Client: unexpected text frame #{inspect(text, limit: 5)}")
    {:noreply, state}
  end

  def handle_info({:request_timeout, ref}, state) do
    {:noreply, %{state | pending: expire(state.pending, ref)}}
  end

  def handle_info({:gun_down, conn, _protocol, reason, _killed}, %{conn: conn} = state) do
    fail_all(state, {:connection_lost, reason})
    {:stop, {:connection_lost, reason}, %{state | pending: :queue.new()}}
  end

  def handle_info({:gun_error, _conn, _stream, reason}, state) do
    fail_all(state, {:send_failed, reason})
    {:stop, {:gun_error, reason}, state}
  end

  ## Response correlation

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

    with {:ok, conn} <- open(host, port, transport),
         {:ok, _protocol} <- :gun.await_up(conn, 10_000) do
      upgrade(conn, path)
    end
  end

  defp open(host, port, transport) do
    case :gun.open(String.to_charlist(host), port, %{protocols: [:http], transport: transport}) do
      {:ok, conn} -> {:ok, conn}
      {:error, reason} -> {:error, {:connect_failed, reason}}
    end
  end

  defp upgrade(conn, path) do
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
  end

  defp settle(data, state) do
    case HostResponse.decode(data) do
      {:ok, response} -> deliver(response, byte_size(data), state)
      {:error, reason} -> fail_oldest(state, reason)
    end
  end

  defp deliver(response, size, %{pending: pending} = state) do
    correlation = correlation_of(response)

    case take_matching(pending, correlation) do
      {nil, _rest} ->
        Logger.warning(
          "FreenetEx.Client: response matched no pending request " <>
            "(correlation=#{inspect(correlation)}, #{size} bytes); discarding"
        )

        state

      {%Pending{} = entry, rest} ->
        cancel(entry.timer)
        reply_to(entry, {:ok, response})
        %{state | pending: rest}
    end
  end

  # An undecodable frame cannot be attributed, so fail the oldest request rather
  # than leave a caller waiting for its timeout.
  defp fail_oldest(%{pending: pending} = state, reason) do
    case :queue.out(pending) do
      {{:value, %Pending{} = entry}, rest} ->
        cancel(entry.timer)
        reply_to(entry, {:error, reason})
        %{state | pending: rest}

      {:empty, _} ->
        Logger.warning("FreenetEx.Client: undecodable frame #{inspect(reason)}; discarding")
        state
    end
  end

  defp correlation_of(%NotFound{instance_id: instance_id}), do: {:instance, instance_id}
  defp correlation_of(%GetResponse{key: %ContractKey{instance: instance}}), do: {:instance, instance}
  defp correlation_of(%PutResponse{key: %ContractKey{instance: instance}}), do: {:instance, instance}
  defp correlation_of(_response), do: :none

  defp take_matching(pending, correlation) do
    entries = :queue.to_list(pending)

    index =
      Enum.find_index(entries, &(&1.correlation == correlation)) ||
        keyless_index(entries, correlation)

    case index do
      nil ->
        {nil, pending}

      index ->
        {entry, rest} = List.pop_at(entries, index)
        {entry, :queue.from_list(rest)}
    end
  end

  # A response we can identify may belong to a request whose identity we could not
  # read (a raw frame via request/3), so fall back to those.
  defp keyless_index(_entries, :none), do: nil
  defp keyless_index(entries, _correlation), do: Enum.find_index(entries, &(&1.correlation == :none))

  ## Timers

  # Reply to the caller with a timeout and leave a tombstone, so the response that
  # eventually arrives is dropped rather than misdelivered.
  defp expire(pending, ref) do
    pending
    |> :queue.to_list()
    |> Enum.map(&maybe_expire(&1, ref))
    |> :queue.from_list()
  end

  defp maybe_expire(%Pending{ref: ref} = entry, ref) do
    reply_to(entry, {:error, :timeout})
    %{entry | from: nil, timer: nil}
  end

  defp maybe_expire(entry, _ref), do: entry

  defp fail_all(state, reason) do
    Enum.each(:queue.to_list(state.pending), &fail(&1, reason))
  end

  defp fail(%Pending{} = entry, reason) do
    cancel(entry.timer)
    reply_to(entry, {:error, reason})
  end

  # `from` is `{pid, tag}`, and a tombstone has already replied to its caller —
  # replying again would send a stale message to a pid that has moved on, or
  # crash on `nil`. One place decides what "reply" means.
  defp reply_to(%Pending{from: nil}, _message), do: :ok
  defp reply_to(%Pending{from: from}, message), do: GenServer.reply(from, message)

  defp cancel(nil), do: :ok
  defp cancel(timer), do: Process.cancel_timer(timer)
end
