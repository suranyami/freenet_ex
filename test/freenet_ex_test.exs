defmodule FreenetExTest do
  use ExUnit.Case, async: true

  doctest FreenetEx

  test "bin_to_wire/1 and wire_to_bin/1 are inverse" do
    bin = :crypto.strong_rand_bytes(32)
    assert bin |> FreenetEx.bin_to_wire() |> FreenetEx.wire_to_bin() == bin
  end

  test "wire_to_bin/1 passes nil through (absent optional field)" do
    assert FreenetEx.wire_to_bin(nil) == nil
  end
end
