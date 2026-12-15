defmodule FreenetEx.Wire.HostResponseTest do
  @moduledoc """
  Frame-to-struct mapping, without a node.

  Encoded here with the same schema module and decoded back, which proves the
  mapping layer (union variant → struct, byte vectors → binaries) independently of
  the transport. The integration suite proves the same mapping against bytes the
  *node* produced, which is the stronger test.
  """

  use ExUnit.Case, async: true

  alias FreenetEx.ContractKey
  alias FreenetEx.Error
  alias FreenetEx.GetResponse
  alias FreenetEx.NotFound
  alias FreenetEx.UnknownResponse
  alias FreenetEx.Wire.Codec
  alias FreenetEx.Wire.HostResponse

  @instance :binary.copy(<<7>>, 32)
  @state :crypto.strong_rand_bytes(64)

  test "NotFound maps instance_id to a binary" do
    frame = %{
      response_type: "host_response.ContractResponse",
      response: %{
        contract_response_type: "host_response.NotFound",
        contract_response: %{instance_id: %{data: bytes(@instance)}}
      }
    }

    assert {:ok, %NotFound{instance_id: @instance}} = decode(frame)
  end

  test "GetResponse maps the key and state to binaries" do
    frame = get_frame(@state)

    assert {:ok, %GetResponse{key: %ContractKey{instance: @instance, code: nil}, state: @state}} =
             decode(frame)
  end

  test "an absent optional code hash is nil, not an empty binary" do
    assert {:ok, %GetResponse{key: %ContractKey{code: nil}}} = decode(get_frame(<<1, 2, 3>>))
  end

  test "Error maps the node's message through unchanged" do
    frame = %{response_type: "host_response.Error", response: %{msg: "nope"}}
    assert {:ok, %Error{message: "nope"}} = decode(frame)
  end

  test "a frame this library does not model is a value, not an error" do
    frame = %{response_type: "host_response.Ok", response: %{msg: "done"}}

    assert {:ok, %UnknownResponse{type: "host_response.Ok", payload: %{msg: "done"}}} =
             decode(frame)
  end

  defp get_frame(state) do
    %{
      response_type: "host_response.ContractResponse",
      response: %{
        contract_response_type: "host_response.GetResponse",
        contract_response: %{
          key: %{instance: %{data: bytes(@instance)}},
          state: bytes(state)
        }
      }
    }
  end

  defp bytes(binary), do: :binary.bin_to_list(binary)

  defp decode(frame) do
    {:ok, binary} = Codec.encode(HostResponse, frame)
    HostResponse.decode(binary)
  end
end
