defmodule FreenetEx.ContractKeyTest do
  @moduledoc """
  Key construction is validation, not a precondition. A caller passing something
  that is not an instance id gets an error tuple, because raising on caller input
  is how a library turns a typo into a crashed supervision tree.
  """

  use ExUnit.Case, async: true

  alias FreenetEx.ContractKey

  doctest ContractKey

  @instance :binary.copy(<<7>>, 32)

  describe "new/2" do
    test "accepts a 32-byte instance id and an optional code hash" do
      code = :binary.copy(<<0xAB>>, 32)
      assert {:ok, %ContractKey{instance: @instance, code: ^code}} = ContractKey.new(@instance, code)
      assert {:ok, %ContractKey{code: nil}} = ContractKey.new(@instance)
    end

    test "rejects a wrong-length instance id without raising" do
      assert {:error, {:invalid_instance_id, "short"}} = ContractKey.new("short")
      assert {:error, {:invalid_instance_id, nil}} = ContractKey.new(nil)
      assert {:error, {:invalid_instance_id, @instance <> "x"}} = ContractKey.new(@instance <> "x")
    end

    test "rejects a non-binary code hash without raising" do
      assert {:error, {:invalid_instance_id, @instance}} = ContractKey.new(@instance, 123)
    end
  end

  describe "fetch/1" do
    test "passes an existing key through" do
      key = %ContractKey{instance: @instance}
      assert {:ok, ^key} = ContractKey.fetch(key)
    end

    test "builds a key from a bare instance id" do
      assert {:ok, %ContractKey{instance: @instance}} = ContractKey.fetch(@instance)
    end

    test "returns an error for anything else" do
      assert {:error, {:invalid_key, %{}}} = ContractKey.fetch(%{})
      assert {:error, {:invalid_instance_id, "nope"}} = ContractKey.fetch("nope")
    end
  end
end
