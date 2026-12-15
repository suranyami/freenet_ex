defmodule FreenetEx.Wire.CodecTest do
  @moduledoc """
  The codec boundary holds the dependency's raising API.

  `flatbuffer` throws from `to_binary/1` on a schema mismatch and can raise from
  `read/1` on a truncated buffer — and a socket can deliver a truncated buffer.
  These tests pin the conversion to tagged tuples, so no caller above this module
  ever needs `try`.
  """

  use ExUnit.Case, async: true

  alias FreenetEx.Wire.Codec
  alias FreenetEx.Wire.HostResponse

  @instance :binary.copy(<<7>>, 32)

  test "a bad value for the schema is an error tuple, not a throw" do
    assert {:error, {:encode_failed, _reason}} =
             Codec.encode(HostResponse, %{response_type: "host_response.Nope"})
  end

  test "a truncated buffer is an error tuple, not an exception" do
    {:ok, binary} = Codec.encode(HostResponse, error_frame("boom"))
    truncated = binary_part(binary, 0, byte_size(binary) - 6)

    assert {:error, {:decode_failed, _reason}} = Codec.decode(HostResponse, truncated)
  end

  test "random bytes are an error tuple, not an exception" do
    assert {:error, {:decode_failed, _reason}} =
             Codec.decode(HostResponse, :crypto.strong_rand_bytes(24))
  end

  test "a valid frame decodes" do
    assert {:ok, %{response_type: "host_response.Error"}} =
             Codec.decode(HostResponse, encoded(error_frame("boom")))
  end

  defp error_frame(message) do
    %{response_type: "host_response.Error", response: %{msg: message}}
  end

  defp encoded(map) do
    {:ok, binary} = Codec.encode(HostResponse, map)
    binary
  end

  @doc false
  def instance, do: @instance
end
