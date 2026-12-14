defmodule FreenetEx.Wire.HostResponse.HostResponseType do
  @moduledoc "Generated from FlatBuffers union host_response.HostResponseType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:ContractResponse, FreenetEx.Wire.HostResponse.ContractResponse.t()}
          | {:DelegateResponse, FreenetEx.Wire.HostResponse.DelegateResponse.t()}
          | {:GenerateRandData, FreenetEx.Wire.HostResponse.GenerateRandData.t()}
          | {:Ok, FreenetEx.Wire.HostResponse.Ok.t()}
          | {:Error, FreenetEx.Wire.HostResponse.Error.t()}
          | {:StreamChunk, FreenetEx.Wire.HostResponse.StreamChunk.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:ContractResponse), do: 1
  def discriminator(:DelegateResponse), do: 2
  def discriminator(:GenerateRandData), do: 3
  def discriminator(:Ok), do: 4
  def discriminator(:Error), do: 5
  def discriminator(:StreamChunk), do: 6

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :ContractResponse
  def variant_atom(2), do: :DelegateResponse
  def variant_atom(3), do: :GenerateRandData
  def variant_atom(4), do: :Ok
  def variant_atom(5), do: :Error
  def variant_atom(6), do: :StreamChunk
  def variant_atom(_), do: nil

  @doc """
  Decode a union value at `abs_pos`, given its discriminator. The
  `abs_pos` is the absolute target of the uoffset_t the table field
  stored — i.e. for a table variant, the table position; for a
  string variant, the start of the u32 length; for a struct variant,
  the start of the inline struct bytes.
  """
  def decode_variant(_buf, 0, _abs_pos), do: nil

  def decode_variant(buf, 1, abs_pos),
    do: {:ContractResponse, FreenetEx.Wire.HostResponse.ContractResponse.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:DelegateResponse, FreenetEx.Wire.HostResponse.DelegateResponse.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do: {:GenerateRandData, FreenetEx.Wire.HostResponse.GenerateRandData.decode_at(buf, abs_pos)}

  def decode_variant(buf, 4, abs_pos),
    do: {:Ok, FreenetEx.Wire.HostResponse.Ok.decode_at(buf, abs_pos)}

  def decode_variant(buf, 5, abs_pos),
    do: {:Error, FreenetEx.Wire.HostResponse.Error.decode_at(buf, abs_pos)}

  def decode_variant(buf, 6, abs_pos),
    do: {:StreamChunk, FreenetEx.Wire.HostResponse.StreamChunk.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :ContractResponse, value),
    do: FreenetEx.Wire.HostResponse.ContractResponse.build(b, value)

  def build_variant(b, :DelegateResponse, value),
    do: FreenetEx.Wire.HostResponse.DelegateResponse.build(b, value)

  def build_variant(b, :GenerateRandData, value),
    do: FreenetEx.Wire.HostResponse.GenerateRandData.build(b, value)

  def build_variant(b, :Ok, value), do: FreenetEx.Wire.HostResponse.Ok.build(b, value)
  def build_variant(b, :Error, value), do: FreenetEx.Wire.HostResponse.Error.build(b, value)

  def build_variant(b, :StreamChunk, value),
    do: FreenetEx.Wire.HostResponse.StreamChunk.build(b, value)

  # JSON helpers — used by table codegen for the paired `_type` and
  # value keys flatc emits.

  @doc false
  # flatc emits the union `_type` key as `"NONE"` (not omitted) when
  # the discriminator is 0, so match that to keep JSON comparisons
  # aligned. The value side stays nil and gets dropped by the
  # caller's `Map.reject`.
  def __to_json_type__(nil), do: "NONE"
  def __to_json_type__({variant, _value}), do: Atom.to_string(variant)

  @doc false
  def __to_json_value__(nil), do: nil

  def __to_json_value__({:ContractResponse, value}),
    do: FreenetEx.Wire.HostResponse.ContractResponse.__to_json_map__(value)

  def __to_json_value__({:DelegateResponse, value}),
    do: FreenetEx.Wire.HostResponse.DelegateResponse.__to_json_map__(value)

  def __to_json_value__({:GenerateRandData, value}),
    do: FreenetEx.Wire.HostResponse.GenerateRandData.__to_json_map__(value)

  def __to_json_value__({:Ok, value}), do: FreenetEx.Wire.HostResponse.Ok.__to_json_map__(value)

  def __to_json_value__({:Error, value}),
    do: FreenetEx.Wire.HostResponse.Error.__to_json_map__(value)

  def __to_json_value__({:StreamChunk, value}),
    do: FreenetEx.Wire.HostResponse.StreamChunk.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("ContractResponse", value),
    do: {:ContractResponse, FreenetEx.Wire.HostResponse.ContractResponse.__from_json_map__(value)}

  def __from_json__("DelegateResponse", value),
    do: {:DelegateResponse, FreenetEx.Wire.HostResponse.DelegateResponse.__from_json_map__(value)}

  def __from_json__("GenerateRandData", value),
    do: {:GenerateRandData, FreenetEx.Wire.HostResponse.GenerateRandData.__from_json_map__(value)}

  def __from_json__("Ok", value),
    do: {:Ok, FreenetEx.Wire.HostResponse.Ok.__from_json_map__(value)}

  def __from_json__("Error", value),
    do: {:Error, FreenetEx.Wire.HostResponse.Error.__from_json_map__(value)}

  def __from_json__("StreamChunk", value),
    do: {:StreamChunk, FreenetEx.Wire.HostResponse.StreamChunk.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.ContractResponse.__verify_at__(buf, abs_pos, depth),
        :ContractResponse
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.DelegateResponse.__verify_at__(buf, abs_pos, depth),
        :DelegateResponse
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.GenerateRandData.__verify_at__(buf, abs_pos, depth),
        :GenerateRandData
      )

  def __verify_variant__(buf, 4, abs_pos, depth),
    do: Wire.verify_path(FreenetEx.Wire.HostResponse.Ok.__verify_at__(buf, abs_pos, depth), :Ok)

  def __verify_variant__(buf, 5, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.Error.__verify_at__(buf, abs_pos, depth),
        :Error
      )

  def __verify_variant__(buf, 6, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.StreamChunk.__verify_at__(buf, abs_pos, depth),
        :StreamChunk
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
