# Read a contract's state from your local node.
#
#   mix run examples/get.exs <instance-id-hex>
#
# The instance id is 32 bytes as hex, because this library takes raw bytes:
#
#   mix run examples/get.exs 6a1f7c…            (64 hex characters)
#
# Start a node first — see docs/DEV_NODE.md. The URL can be overridden with
# FREENET_EX_NODE_URL.
#
# This is the canonical example: the smallest thing that shows the shape of the
# API — one supervised client, a key, a tagged result, no exceptions.

defmodule Example.Get do
  @moduledoc false

  alias FreenetEx.{Client, ContractKey, GetResponse}

  def main(argv) do
    with {:ok, instance} <- instance_id(argv),
         {:ok, key} <- ContractKey.new(instance),
         # A negative Get is a network lookup: seconds, and on a busy node tens of
         # seconds. The default is 30 s; a demo that times out looks broken.
         {:ok, client} <- Client.start_link(url: url(), timeout: 90_000) do
      report(Client.get(client, key))
    else
      {:error, reason} -> IO.puts("could not start: #{inspect(reason)}")
    end
  end

  # A hex string on the command line, or a clear message about what was wanted.
  defp instance_id([hex]) when byte_size(hex) == 64 do
    case Base.decode16(hex, case: :mixed) do
      {:ok, instance} -> {:ok, instance}
      :error -> {:error, :not_hex}
    end
  end

  defp instance_id(_argv), do: {:error, :expected_one_hex_instance_id}

  defp url do
    System.get_env("FREENET_EX_NODE_URL", "ws://127.0.0.1:7509/v1/contract/command")
  end

  # Exhaustive on purpose: a new response type should make this example fail to
  # compile rather than fall into a catch-all.
  defp report({:ok, %GetResponse{state: state, key: key}}) do
    IO.puts("found #{byte_size(state)} bytes of state for #{Base.encode16(key.instance, case: :lower)}")
  end

  defp report({:error, :not_found}) do
    IO.puts("not found — the node searched the network and has no such contract")
  end

  defp report({:error, {:host_error, message}}), do: IO.puts("node rejected the request: #{message}")

  defp report({:error, reason}) do
    IO.puts("error: #{inspect(reason)}")
  end
end

Example.Get.main(System.argv())
