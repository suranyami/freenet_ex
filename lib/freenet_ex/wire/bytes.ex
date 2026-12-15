defmodule FreenetEx.Wire.Bytes do
  @moduledoc """
  Conversion between binaries and the codec's list-of-bytes representation.

  `flatbuffer` models FlatBuffers `[ubyte]` fields as lists of 0..255 integers —
  the schema's shape, not Elixir's. Everything above the wire layer stays in
  binaries, because that is what callers have and what pattern matching on a
  32-byte instance id expects.

  Note the asymmetry that FlatBuffers forces: an absent optional vector and a
  present-but-empty one both decode to `[]`, so `to_optional_binary/1` has to
  choose. It returns `nil`, which is what "no code hash" means for a key.
  """

  @doc "Binaries to the wire's list form. `nil` passes through."
  @spec to_list(binary() | nil) :: [0..255] | nil
  def to_list(nil), do: nil
  def to_list(binary) when is_binary(binary), do: :binary.bin_to_list(binary)

  @doc "A required vector field to a binary. Absent decodes to `[]`, i.e. `\"\"`."
  @spec to_binary([0..255] | nil) :: binary()
  def to_binary(nil), do: ""
  def to_binary(list) when is_list(list), do: :erlang.list_to_binary(list)

  @doc "An optional vector field to a binary or `nil`."
  @spec to_optional_binary([0..255] | nil) :: binary() | nil
  def to_optional_binary(nil), do: nil
  def to_optional_binary([]), do: nil
  def to_optional_binary(list) when is_list(list), do: :erlang.list_to_binary(list)
end
