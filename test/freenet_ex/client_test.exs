defmodule FreenetEx.ClientTest do
  @moduledoc """
  Integration tests against a running Freenet node.

  Excluded by default; run with:

      mix test --include node

  The node URL comes from `FREENET_EX_NODE_URL`, default
  `ws://127.0.0.1:7509/v1/contract/command`. See `docs/DEV_NODE.md`.

  The node is the reference implementation: a frame it accepts and answers is a
  frame that is *correct*, which no amount of round-tripping against ourselves
  proves. That is also why these tests are slow — a negative `Get` is a network
  lookup taking seconds, not a cache miss.

  ## Known flake risk

  "a timed-out request does not corrupt the next one" holds two network lookups in
  the air at once, so its duration is whatever the node's retry loops take — tens of
  seconds, occasionally longer. The honest fix is a transport seam (inject the
  frame source) so correlation can be tested deterministically; until then this test
  is the one to suspect first if the suite goes red without a code change. Do not
  "fix" it by relaxing the assertion.
  """

  use ExUnit.Case, async: false

  alias FreenetEx.Client
  alias FreenetEx.ContractKey
  alias FreenetEx.NotFound
  alias FreenetEx.Wire.ClientRequest

  @moduletag :node
  @moduletag timeout: 240_000

  setup do
    # A negative Get is a network lookup: measured at 5-8 s, longer when the node
    # is busy. Generous timeouts keep these tests about correctness, not latency.
    {:ok, client} = Client.start_link(url: node_url(), timeout: 60_000)
    %{client: client}
  end

  defp node_url do
    System.get_env("FREENET_EX_NODE_URL", "ws://127.0.0.1:7509/v1/contract/command")
  end

  defp frame_for(instance) do
    with {:ok, key} <- ContractKey.new(instance) do
      ClientRequest.get_frame(key)
    end
  end

  describe "get/3" do
    test "an unhosted instance id comes back not_found", %{client: client} do
      assert {:error, :not_found} = Client.get(client, :crypto.strong_rand_bytes(32))
    end

    test "an invalid key is an error value, not an exception", %{client: client} do
      assert {:error, {:invalid_instance_id, "nope"}} = Client.get(client, "nope")
    end
  end

  describe "request/3" do
    test "the NotFound echoes the instance id we asked for", %{client: client} do
      # Correlation: a response attributed to the wrong request would carry a
      # different id.
      instance = :crypto.strong_rand_bytes(32)
      {:ok, frame} = frame_for(instance)

      assert {:ok, %NotFound{instance_id: ^instance}} = Client.request(client, frame)
    end

    test "sequential requests stay correlated", %{client: client} do
      for _ <- 1..3 do
        instance = :crypto.strong_rand_bytes(32)
        {:ok, frame} = frame_for(instance)

        assert {:ok, %NotFound{instance_id: ^instance}} = Client.request(client, frame)
      end
    end

    test "a timed-out request does not corrupt the next one", %{client: client} do
      # The reproduction for out-of-order responses. The first request expires
      # almost immediately and leaves a tombstone; the node answers it seconds
      # later, by which time a second request is in flight. Correlation is on
      # identity, so the late response is dropped, not given to the next caller.
      assert {:error, :timeout} =
               Client.get(client, :crypto.strong_rand_bytes(32), timeout: 1)

      instance = :crypto.strong_rand_bytes(32)
      {:ok, frame} = frame_for(instance)

      assert {:ok, %NotFound{instance_id: ^instance}} =
               Client.request(client, frame, timeout: 120_000)
    end
  end
end
