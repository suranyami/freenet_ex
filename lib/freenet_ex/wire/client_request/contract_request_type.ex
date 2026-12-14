defmodule FreenetEx.Wire.ClientRequest.ContractRequestType do
  @moduledoc "Generated from FlatBuffers union client_request.ContractRequestType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:Put, FreenetEx.Wire.ClientRequest.Put.t()}
          | {:Update, FreenetEx.Wire.ClientRequest.Update.t()}
          | {:Get, FreenetEx.Wire.ClientRequest.Get.t()}
          | {:Subscribe, FreenetEx.Wire.ClientRequest.Subscribe.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:Put), do: 1
  def discriminator(:Update), do: 2
  def discriminator(:Get), do: 3
  def discriminator(:Subscribe), do: 4

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :Put
  def variant_atom(2), do: :Update
  def variant_atom(3), do: :Get
  def variant_atom(4), do: :Subscribe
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
    do: {:Put, FreenetEx.Wire.ClientRequest.Put.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:Update, FreenetEx.Wire.ClientRequest.Update.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do: {:Get, FreenetEx.Wire.ClientRequest.Get.decode_at(buf, abs_pos)}

  def decode_variant(buf, 4, abs_pos),
    do: {:Subscribe, FreenetEx.Wire.ClientRequest.Subscribe.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}
  def build_variant(b, :Put, value), do: FreenetEx.Wire.ClientRequest.Put.build(b, value)
  def build_variant(b, :Update, value), do: FreenetEx.Wire.ClientRequest.Update.build(b, value)
  def build_variant(b, :Get, value), do: FreenetEx.Wire.ClientRequest.Get.build(b, value)

  def build_variant(b, :Subscribe, value),
    do: FreenetEx.Wire.ClientRequest.Subscribe.build(b, value)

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

  def __to_json_value__({:Put, value}),
    do: FreenetEx.Wire.ClientRequest.Put.__to_json_map__(value)

  def __to_json_value__({:Update, value}),
    do: FreenetEx.Wire.ClientRequest.Update.__to_json_map__(value)

  def __to_json_value__({:Get, value}),
    do: FreenetEx.Wire.ClientRequest.Get.__to_json_map__(value)

  def __to_json_value__({:Subscribe, value}),
    do: FreenetEx.Wire.ClientRequest.Subscribe.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("Put", value),
    do: {:Put, FreenetEx.Wire.ClientRequest.Put.__from_json_map__(value)}

  def __from_json__("Update", value),
    do: {:Update, FreenetEx.Wire.ClientRequest.Update.__from_json_map__(value)}

  def __from_json__("Get", value),
    do: {:Get, FreenetEx.Wire.ClientRequest.Get.__from_json_map__(value)}

  def __from_json__("Subscribe", value),
    do: {:Subscribe, FreenetEx.Wire.ClientRequest.Subscribe.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(FreenetEx.Wire.ClientRequest.Put.__verify_at__(buf, abs_pos, depth), :Put)

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.Update.__verify_at__(buf, abs_pos, depth),
        :Update
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(FreenetEx.Wire.ClientRequest.Get.__verify_at__(buf, abs_pos, depth), :Get)

  def __verify_variant__(buf, 4, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.Subscribe.__verify_at__(buf, abs_pos, depth),
        :Subscribe
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
