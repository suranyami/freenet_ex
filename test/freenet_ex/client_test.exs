defmodule FreenetEx.ClientTest do
  @moduledoc """
  Integration tests against a running Freenet node.

  Excluded by default; run with:

      mix test --include node

  The node URL comes from `FREENET_EX_NODE_URL`, default
  `ws://127.0.0.1:7509/v1/contract/command`. See `docs/DEV_NODE.md`.

  These are the tests that matter for the codec: the node is the reference
  implementation, so a frame that `freenet-core` accepts and answers is a frame
  that is *correct*, which no amount of round-tripping against ourselves proves.
  """

  # Not async: each test opens its own connection, and a negative Get is a
  # multi-second network lookup on the node. Running these in parallel against
  # one node turns them into a latency test.
  use ExUnit.Case, async: false

  @moduletag :node
  @moduletag timeout: 180_000

  setup do
    # A negative Get is a network lookup: measured at 5-8 s, and longer when
    # the node is busy. 60 s keeps the suite about correctness, not latency.
    {:ok, pid} = FreenetEx.Client.start_link(url: node_url(), timeout: 60_000)
    %{client: pid}
  end

  defp node_url do
    System.get_env("FREENET_EX_NODE_URL", "ws://127.0.0.1:7509/v1/contract/command")
  end

  describe "against a live node" do
    test "a Get for an unhosted instance id comes back NotFound", %{client: client} do
      instance = :crypto.strong_rand_bytes(32)

      assert {:error, :not_found} = FreenetEx.Client.get(client, instance)
    end

    test "the NotFound echoes the instance id we asked for", %{client: client} do
      # Proves request/response correlation: a response attributed to the wrong
      # request would carry a different id.
      instance = :crypto.strong_rand_bytes(32)

      frame = get_frame(instance)
      assert {:ok, response} = FreenetEx.Client.request(client, frame)

      assert {:ContractResponse, %{contract_response: {:NotFound, not_found}}} = response.response
      assert FreenetEx.wire_to_bin(not_found.instance_id.data) == instance
    end

    test "sequential requests stay correlated", %{client: client} do
      ids = for _ <- 1..3, do: :crypto.strong_rand_bytes(32)

      results =
        Enum.map(ids, fn id ->
          {:ok, response} = FreenetEx.Client.request(client, get_frame(id))
          {:ContractResponse, %{contract_response: {:NotFound, nf}}} = response.response
          {id, FreenetEx.wire_to_bin(nf.instance_id.data)}
        end)

      assert Enum.all?(results, fn {sent, echoed} -> sent == echoed end)
    end

    test "a timed-out request does not corrupt the next one", %{client: client} do
      # The reproduction for out-of-order responses. The first request expires
      # almost immediately and leaves a tombstone; the node answers it ~7 s later,
      # by which time a second request is in flight. Correlation is on identity,
      # so the late response is dropped and the second caller gets its own.
      # 1 ms is short enough that the first request certainly expires, leaving a
      # tombstone in the queue. The node's reply to it must then be discarded,
      # and the next request must still be answered correctly.
      first = :crypto.strong_rand_bytes(32)
      assert {:error, :timeout} = FreenetEx.Client.get(client, first, timeout: 1)

      second = :crypto.strong_rand_bytes(32)
      {:ok, response} = FreenetEx.Client.request(client, get_frame(second), timeout: 60_000)

      assert {:ContractResponse, %{contract_response: {:NotFound, nf}}} = response.response
      assert FreenetEx.wire_to_bin(nf.instance_id.data) == second
    end
  end

  defp get_frame(instance) do
    alias FreenetEx.Wire.ClientRequest.ClientRequest
    alias FreenetEx.Wire.ClientRequest.ContractRequest
    alias FreenetEx.Wire.ClientRequest.Get

    %ClientRequest{
      client_request:
        {:ContractRequest,
         %ContractRequest{
           contract_request:
             {:Get,
              %Get{
                key: %FreenetEx.Wire.ClientRequest.ContractKey{
                  instance: %FreenetEx.Wire.ClientRequest.ContractInstanceId{
                    data: FreenetEx.bin_to_wire(instance)
                  },
                  code: nil
                },
                fetch_contract: false,
                subscribe: false,
                blocking_subscribe: false
              }}
         }}
    }
  end
end
