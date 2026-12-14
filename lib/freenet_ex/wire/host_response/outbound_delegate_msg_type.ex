defmodule FreenetEx.Wire.HostResponse.OutboundDelegateMsgType do
  @moduledoc "Generated from FlatBuffers union host_response.OutboundDelegateMsgType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:common_ApplicationMessage, FreenetEx.Wire.HostResponse.ApplicationMessage.t()}
          | {:RequestUserInput, FreenetEx.Wire.HostResponse.RequestUserInput.t()}
          | {:ContextUpdated, FreenetEx.Wire.HostResponse.ContextUpdated.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:common_ApplicationMessage), do: 1
  def discriminator(:RequestUserInput), do: 2
  def discriminator(:ContextUpdated), do: 3

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :common_ApplicationMessage
  def variant_atom(2), do: :RequestUserInput
  def variant_atom(3), do: :ContextUpdated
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
    do:
      {:common_ApplicationMessage,
       FreenetEx.Wire.HostResponse.ApplicationMessage.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:RequestUserInput, FreenetEx.Wire.HostResponse.RequestUserInput.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do: {:ContextUpdated, FreenetEx.Wire.HostResponse.ContextUpdated.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :common_ApplicationMessage, value),
    do: FreenetEx.Wire.HostResponse.ApplicationMessage.build(b, value)

  def build_variant(b, :RequestUserInput, value),
    do: FreenetEx.Wire.HostResponse.RequestUserInput.build(b, value)

  def build_variant(b, :ContextUpdated, value),
    do: FreenetEx.Wire.HostResponse.ContextUpdated.build(b, value)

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

  def __to_json_value__({:common_ApplicationMessage, value}),
    do: FreenetEx.Wire.HostResponse.ApplicationMessage.__to_json_map__(value)

  def __to_json_value__({:RequestUserInput, value}),
    do: FreenetEx.Wire.HostResponse.RequestUserInput.__to_json_map__(value)

  def __to_json_value__({:ContextUpdated, value}),
    do: FreenetEx.Wire.HostResponse.ContextUpdated.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("common_ApplicationMessage", value),
    do:
      {:common_ApplicationMessage,
       FreenetEx.Wire.HostResponse.ApplicationMessage.__from_json_map__(value)}

  def __from_json__("RequestUserInput", value),
    do: {:RequestUserInput, FreenetEx.Wire.HostResponse.RequestUserInput.__from_json_map__(value)}

  def __from_json__("ContextUpdated", value),
    do: {:ContextUpdated, FreenetEx.Wire.HostResponse.ContextUpdated.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.ApplicationMessage.__verify_at__(buf, abs_pos, depth),
        :common_ApplicationMessage
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.RequestUserInput.__verify_at__(buf, abs_pos, depth),
        :RequestUserInput
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.ContextUpdated.__verify_at__(buf, abs_pos, depth),
        :ContextUpdated
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
