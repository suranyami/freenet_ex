defmodule FreenetEx.Wire.ClientRequest.DelegateRequestType do
  @moduledoc "Generated from FlatBuffers union client_request.DelegateRequestType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:ApplicationMessages, FreenetEx.Wire.ClientRequest.ApplicationMessages.t()}
          | {:RegisterDelegate, FreenetEx.Wire.ClientRequest.RegisterDelegate.t()}
          | {:UnregisterDelegate, FreenetEx.Wire.ClientRequest.UnregisterDelegate.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:ApplicationMessages), do: 1
  def discriminator(:RegisterDelegate), do: 2
  def discriminator(:UnregisterDelegate), do: 3

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :ApplicationMessages
  def variant_atom(2), do: :RegisterDelegate
  def variant_atom(3), do: :UnregisterDelegate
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
      {:ApplicationMessages,
       FreenetEx.Wire.ClientRequest.ApplicationMessages.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:RegisterDelegate, FreenetEx.Wire.ClientRequest.RegisterDelegate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do:
      {:UnregisterDelegate,
       FreenetEx.Wire.ClientRequest.UnregisterDelegate.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :ApplicationMessages, value),
    do: FreenetEx.Wire.ClientRequest.ApplicationMessages.build(b, value)

  def build_variant(b, :RegisterDelegate, value),
    do: FreenetEx.Wire.ClientRequest.RegisterDelegate.build(b, value)

  def build_variant(b, :UnregisterDelegate, value),
    do: FreenetEx.Wire.ClientRequest.UnregisterDelegate.build(b, value)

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

  def __to_json_value__({:ApplicationMessages, value}),
    do: FreenetEx.Wire.ClientRequest.ApplicationMessages.__to_json_map__(value)

  def __to_json_value__({:RegisterDelegate, value}),
    do: FreenetEx.Wire.ClientRequest.RegisterDelegate.__to_json_map__(value)

  def __to_json_value__({:UnregisterDelegate, value}),
    do: FreenetEx.Wire.ClientRequest.UnregisterDelegate.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("ApplicationMessages", value),
    do:
      {:ApplicationMessages,
       FreenetEx.Wire.ClientRequest.ApplicationMessages.__from_json_map__(value)}

  def __from_json__("RegisterDelegate", value),
    do:
      {:RegisterDelegate, FreenetEx.Wire.ClientRequest.RegisterDelegate.__from_json_map__(value)}

  def __from_json__("UnregisterDelegate", value),
    do:
      {:UnregisterDelegate,
       FreenetEx.Wire.ClientRequest.UnregisterDelegate.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.ApplicationMessages.__verify_at__(buf, abs_pos, depth),
        :ApplicationMessages
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.RegisterDelegate.__verify_at__(buf, abs_pos, depth),
        :RegisterDelegate
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.UnregisterDelegate.__verify_at__(buf, abs_pos, depth),
        :UnregisterDelegate
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
