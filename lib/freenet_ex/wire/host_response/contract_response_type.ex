defmodule FreenetEx.Wire.HostResponse.ContractResponseType do
  @moduledoc "Generated from FlatBuffers union host_response.ContractResponseType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:GetResponse, FreenetEx.Wire.HostResponse.GetResponse.t()}
          | {:PutResponse, FreenetEx.Wire.HostResponse.PutResponse.t()}
          | {:UpdateNotification, FreenetEx.Wire.HostResponse.UpdateNotification.t()}
          | {:UpdateResponse, FreenetEx.Wire.HostResponse.UpdateResponse.t()}
          | {:NotFound, FreenetEx.Wire.HostResponse.NotFound.t()}
          | {:SubscribeResponse, FreenetEx.Wire.HostResponse.SubscribeResponse.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:GetResponse), do: 1
  def discriminator(:PutResponse), do: 2
  def discriminator(:UpdateNotification), do: 3
  def discriminator(:UpdateResponse), do: 4
  def discriminator(:NotFound), do: 5
  def discriminator(:SubscribeResponse), do: 6

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :GetResponse
  def variant_atom(2), do: :PutResponse
  def variant_atom(3), do: :UpdateNotification
  def variant_atom(4), do: :UpdateResponse
  def variant_atom(5), do: :NotFound
  def variant_atom(6), do: :SubscribeResponse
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
    do: {:GetResponse, FreenetEx.Wire.HostResponse.GetResponse.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:PutResponse, FreenetEx.Wire.HostResponse.PutResponse.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do:
      {:UpdateNotification,
       FreenetEx.Wire.HostResponse.UpdateNotification.decode_at(buf, abs_pos)}

  def decode_variant(buf, 4, abs_pos),
    do: {:UpdateResponse, FreenetEx.Wire.HostResponse.UpdateResponse.decode_at(buf, abs_pos)}

  def decode_variant(buf, 5, abs_pos),
    do: {:NotFound, FreenetEx.Wire.HostResponse.NotFound.decode_at(buf, abs_pos)}

  def decode_variant(buf, 6, abs_pos),
    do:
      {:SubscribeResponse, FreenetEx.Wire.HostResponse.SubscribeResponse.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :GetResponse, value),
    do: FreenetEx.Wire.HostResponse.GetResponse.build(b, value)

  def build_variant(b, :PutResponse, value),
    do: FreenetEx.Wire.HostResponse.PutResponse.build(b, value)

  def build_variant(b, :UpdateNotification, value),
    do: FreenetEx.Wire.HostResponse.UpdateNotification.build(b, value)

  def build_variant(b, :UpdateResponse, value),
    do: FreenetEx.Wire.HostResponse.UpdateResponse.build(b, value)

  def build_variant(b, :NotFound, value), do: FreenetEx.Wire.HostResponse.NotFound.build(b, value)

  def build_variant(b, :SubscribeResponse, value),
    do: FreenetEx.Wire.HostResponse.SubscribeResponse.build(b, value)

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

  def __to_json_value__({:GetResponse, value}),
    do: FreenetEx.Wire.HostResponse.GetResponse.__to_json_map__(value)

  def __to_json_value__({:PutResponse, value}),
    do: FreenetEx.Wire.HostResponse.PutResponse.__to_json_map__(value)

  def __to_json_value__({:UpdateNotification, value}),
    do: FreenetEx.Wire.HostResponse.UpdateNotification.__to_json_map__(value)

  def __to_json_value__({:UpdateResponse, value}),
    do: FreenetEx.Wire.HostResponse.UpdateResponse.__to_json_map__(value)

  def __to_json_value__({:NotFound, value}),
    do: FreenetEx.Wire.HostResponse.NotFound.__to_json_map__(value)

  def __to_json_value__({:SubscribeResponse, value}),
    do: FreenetEx.Wire.HostResponse.SubscribeResponse.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("GetResponse", value),
    do: {:GetResponse, FreenetEx.Wire.HostResponse.GetResponse.__from_json_map__(value)}

  def __from_json__("PutResponse", value),
    do: {:PutResponse, FreenetEx.Wire.HostResponse.PutResponse.__from_json_map__(value)}

  def __from_json__("UpdateNotification", value),
    do:
      {:UpdateNotification,
       FreenetEx.Wire.HostResponse.UpdateNotification.__from_json_map__(value)}

  def __from_json__("UpdateResponse", value),
    do: {:UpdateResponse, FreenetEx.Wire.HostResponse.UpdateResponse.__from_json_map__(value)}

  def __from_json__("NotFound", value),
    do: {:NotFound, FreenetEx.Wire.HostResponse.NotFound.__from_json_map__(value)}

  def __from_json__("SubscribeResponse", value),
    do:
      {:SubscribeResponse, FreenetEx.Wire.HostResponse.SubscribeResponse.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.GetResponse.__verify_at__(buf, abs_pos, depth),
        :GetResponse
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.PutResponse.__verify_at__(buf, abs_pos, depth),
        :PutResponse
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.UpdateNotification.__verify_at__(buf, abs_pos, depth),
        :UpdateNotification
      )

  def __verify_variant__(buf, 4, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.UpdateResponse.__verify_at__(buf, abs_pos, depth),
        :UpdateResponse
      )

  def __verify_variant__(buf, 5, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.NotFound.__verify_at__(buf, abs_pos, depth),
        :NotFound
      )

  def __verify_variant__(buf, 6, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.HostResponse.SubscribeResponse.__verify_at__(buf, abs_pos, depth),
        :SubscribeResponse
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
