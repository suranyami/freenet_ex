defmodule FreenetEx.ExamplesTest do
  @moduledoc """
  The examples are executed, not just committed.

  An example that no longer runs is worse than no example: it teaches the wrong
  thing with the authority of documentation. These run the actual scripts a reader
  would copy, against the live node, and assert on their output.
  """

  use ExUnit.Case, async: false

  @moduletag :node
  # Generous because the example performs a real network lookup: a negative Get is
  # 5-8 s typically and can pass a minute when the node is busy joining the ring.
  @moduletag timeout: 240_000

  test "examples/get.exs runs and reports not_found for an unhosted contract" do
    instance = Base.encode16(:crypto.strong_rand_bytes(32), case: :lower)

    {output, status} =
      System.cmd("mix", ["run", "examples/get.exs", instance],
        stderr_to_stdout: true,
        env: [{"MIX_ENV", "dev"}]
      )

    assert status == 0, "example exited #{status}:\n#{output}"
    assert output =~ "not found"
  end

  test "examples/get.exs explains a bad argument instead of crashing" do
    {output, status} = System.cmd("mix", ["run", "examples/get.exs", "nope"], stderr_to_stdout: true)

    assert status == 0, "example exited #{status}:\n#{output}"
    assert output =~ "could not start"
  end
end
