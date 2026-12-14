defmodule FreenetEx.Wire.ClientRequest.UpdateDataType do
  @moduledoc "Generated from FlatBuffers union common.UpdateDataType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:StateUpdate, FreenetEx.Wire.ClientRequest.StateUpdate.t()}
          | {:DeltaUpdate, FreenetEx.Wire.ClientRequest.DeltaUpdate.t()}
          | {:StateAndDeltaUpdate, FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.t()}
          | {:RelatedStateUpdate, FreenetEx.Wire.ClientRequest.RelatedStateUpdate.t()}
          | {:RelatedDeltaUpdate, FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.t()}
          | {:RelatedStateAndDeltaUpdate,
             FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:StateUpdate), do: 1
  def discriminator(:DeltaUpdate), do: 2
  def discriminator(:StateAndDeltaUpdate), do: 3
  def discriminator(:RelatedStateUpdate), do: 4
  def discriminator(:RelatedDeltaUpdate), do: 5
  def discriminator(:RelatedStateAndDeltaUpdate), do: 6

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :StateUpdate
  def variant_atom(2), do: :DeltaUpdate
  def variant_atom(3), do: :StateAndDeltaUpdate
  def variant_atom(4), do: :RelatedStateUpdate
  def variant_atom(5), do: :RelatedDeltaUpdate
  def variant_atom(6), do: :RelatedStateAndDeltaUpdate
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
    do: {:StateUpdate, FreenetEx.Wire.ClientRequest.StateUpdate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:DeltaUpdate, FreenetEx.Wire.ClientRequest.DeltaUpdate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do:
      {:StateAndDeltaUpdate,
       FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 4, abs_pos),
    do:
      {:RelatedStateUpdate,
       FreenetEx.Wire.ClientRequest.RelatedStateUpdate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 5, abs_pos),
    do:
      {:RelatedDeltaUpdate,
       FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 6, abs_pos),
    do:
      {:RelatedStateAndDeltaUpdate,
       FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :StateUpdate, value),
    do: FreenetEx.Wire.ClientRequest.StateUpdate.build(b, value)

  def build_variant(b, :DeltaUpdate, value),
    do: FreenetEx.Wire.ClientRequest.DeltaUpdate.build(b, value)

  def build_variant(b, :StateAndDeltaUpdate, value),
    do: FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.build(b, value)

  def build_variant(b, :RelatedStateUpdate, value),
    do: FreenetEx.Wire.ClientRequest.RelatedStateUpdate.build(b, value)

  def build_variant(b, :RelatedDeltaUpdate, value),
    do: FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.build(b, value)

  def build_variant(b, :RelatedStateAndDeltaUpdate, value),
    do: FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.build(b, value)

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

  def __to_json_value__({:StateUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.StateUpdate.__to_json_map__(value)

  def __to_json_value__({:DeltaUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.DeltaUpdate.__to_json_map__(value)

  def __to_json_value__({:StateAndDeltaUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.__to_json_map__(value)

  def __to_json_value__({:RelatedStateUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.RelatedStateUpdate.__to_json_map__(value)

  def __to_json_value__({:RelatedDeltaUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.__to_json_map__(value)

  def __to_json_value__({:RelatedStateAndDeltaUpdate, value}),
    do: FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("StateUpdate", value),
    do: {:StateUpdate, FreenetEx.Wire.ClientRequest.StateUpdate.__from_json_map__(value)}

  def __from_json__("DeltaUpdate", value),
    do: {:DeltaUpdate, FreenetEx.Wire.ClientRequest.DeltaUpdate.__from_json_map__(value)}

  def __from_json__("StateAndDeltaUpdate", value),
    do:
      {:StateAndDeltaUpdate,
       FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.__from_json_map__(value)}

  def __from_json__("RelatedStateUpdate", value),
    do:
      {:RelatedStateUpdate,
       FreenetEx.Wire.ClientRequest.RelatedStateUpdate.__from_json_map__(value)}

  def __from_json__("RelatedDeltaUpdate", value),
    do:
      {:RelatedDeltaUpdate,
       FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.__from_json_map__(value)}

  def __from_json__("RelatedStateAndDeltaUpdate", value),
    do:
      {:RelatedStateAndDeltaUpdate,
       FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.StateUpdate.__verify_at__(buf, abs_pos, depth),
        :StateUpdate
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.DeltaUpdate.__verify_at__(buf, abs_pos, depth),
        :DeltaUpdate
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.StateAndDeltaUpdate.__verify_at__(buf, abs_pos, depth),
        :StateAndDeltaUpdate
      )

  def __verify_variant__(buf, 4, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.RelatedStateUpdate.__verify_at__(buf, abs_pos, depth),
        :RelatedStateUpdate
      )

  def __verify_variant__(buf, 5, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.RelatedDeltaUpdate.__verify_at__(buf, abs_pos, depth),
        :RelatedDeltaUpdate
      )

  def __verify_variant__(buf, 6, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.RelatedStateAndDeltaUpdate.__verify_at__(
          buf,
          abs_pos,
          depth
        ),
        :RelatedStateAndDeltaUpdate
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
