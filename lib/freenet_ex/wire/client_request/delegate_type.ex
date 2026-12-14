defmodule FreenetEx.Wire.ClientRequest.DelegateType do
  @moduledoc "Generated from FlatBuffers union client_request.DelegateType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t :: nil | {:WasmDelegateV1, FreenetEx.Wire.ClientRequest.WasmDelegateV1.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:WasmDelegateV1), do: 1

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :WasmDelegateV1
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
    do: {:WasmDelegateV1, FreenetEx.Wire.ClientRequest.WasmDelegateV1.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :WasmDelegateV1, value),
    do: FreenetEx.Wire.ClientRequest.WasmDelegateV1.build(b, value)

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

  def __to_json_value__({:WasmDelegateV1, value}),
    do: FreenetEx.Wire.ClientRequest.WasmDelegateV1.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("WasmDelegateV1", value),
    do: {:WasmDelegateV1, FreenetEx.Wire.ClientRequest.WasmDelegateV1.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.WasmDelegateV1.__verify_at__(buf, abs_pos, depth),
        :WasmDelegateV1
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
