# Throwaway probe: does the node's WebSocket accept a Get, and does it
# require an Authenticate frame first? Run with:
#
#   mix run scripts/probe.exs
#
# Not part of the library; kept in the repo because it is the fastest way to
# re-establish ground truth about the wire after a node upgrade.

Application.ensure_all_started(:gun)

alias FreenetEx.Wire.ClientRequest.{
  ClientRequest,
  ContractInstanceId,
  ContractKey,
  ContractRequest,
  Get
}

url = System.get_env("FREENET_EX_NODE_URL", "http://127.0.0.1:7509")
uri = URI.parse(url)

{:ok, conn} = :gun.open(String.to_charlist(uri.host), uri.port, %{protocols: [:http]})
{:ok, _} = :gun.await_up(conn, 5_000)
IO.puts("connected to #{uri.host}:#{uri.port}")

stream = :gun.ws_upgrade(conn, ~c"/v1/contract/command")

receive do
  {:gun_upgrade, ^conn, ^stream, protocols, headers} ->
    IO.puts("ws upgraded, protocols=#{inspect(protocols)} headers=#{inspect(headers)}")

  {:gun_response, ^conn, ^stream, fin, status, headers} ->
    IO.puts("ws upgrade REFUSED: #{status} fin=#{inspect(fin)} #{inspect(headers)}")
    System.halt(1)

  {:gun_error, ^conn, reason} ->
    IO.puts("gun error: #{inspect(reason)}")
    System.halt(1)
after
  5_000 ->
    IO.puts("no upgrade response in 5s")
    System.halt(1)
end

# Does the node say anything unprompted (e.g. an auth challenge)?
receive do
  msg -> IO.puts("unprompted on connect: #{inspect(msg, limit: 8)}")
after
  1_000 -> IO.puts("node sent nothing on connect")
end

# A Get whose instance id is 32 random bytes: nothing can be hosted under it,
# so a correct round trip must come back as NotFound.
instance = :crypto.strong_rand_bytes(32)

request = %ClientRequest{
  client_request:
    {:ContractRequest,
     %ContractRequest{
       contract_request:
         {:Get,
          %Get{
            key: %ContractKey{
              instance: %ContractInstanceId{data: FreenetEx.bin_to_wire(instance)},
              code: nil
            },
            fetch_contract: false,
            subscribe: false,
            blocking_subscribe: false
          }}
     }}
}

{:ok, frame} = ClientRequest.encode(request)
IO.puts("sending #{byte_size(frame)}-byte ClientRequest (not size-prefixed)")
:gun.ws_send(conn, stream, {:binary, frame})

deadline = System.monotonic_time(:millisecond) + 15_000

receive_loop = fn receive_loop, n ->
  remaining = deadline - System.monotonic_time(:millisecond)

  if remaining > 0 do
    receive do
      {:gun_ws, ^conn, ^stream, {:binary, data}} ->
        IO.puts("\nframe #{n}: #{byte_size(data)} bytes")

        case FreenetEx.Wire.HostResponse.HostResponse.decode(data) do
          {:ok, decoded} ->
            IO.puts("decoded: #{inspect(decoded.response, limit: :infinity, pretty: true)}")
            {:ok, _} = {:ok, decoded}

          {:error, reason} ->
            IO.puts("DECODE FAILED: #{inspect(reason)}")
        end

        receive_loop.(receive_loop, n + 1)

      other ->
        IO.puts("other: #{inspect(other, limit: 8)}")
        receive_loop.(receive_loop, n)
    after
      remaining -> :timeout
    end
  else
    :deadline
  end
end

IO.inspect(receive_loop.(receive_loop, 1), label: "outcome")
:gun.close(conn)
