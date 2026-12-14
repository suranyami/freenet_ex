defmodule FreenetEx.Wire.ClientRequest.ClientRequestType do
  @moduledoc "Generated from FlatBuffers union client_request.ClientRequestType. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  @type t ::
          nil
          | {:ContractRequest, FreenetEx.Wire.ClientRequest.ContractRequest.t()}
          | {:DelegateRequest, FreenetEx.Wire.ClientRequest.DelegateRequest.t()}
          | {:Disconnect, FreenetEx.Wire.ClientRequest.Disconnect.t()}
          | {:Authenticate, FreenetEx.Wire.ClientRequest.Authenticate.t()}
          | {:StreamChunk, FreenetEx.Wire.ClientRequest.StreamChunk.t()}

  @doc "Integer discriminator for a variant atom (0 for :NONE)."
  @spec discriminator(atom()) :: non_neg_integer()
  def discriminator(:NONE), do: 0
  def discriminator(:ContractRequest), do: 1
  def discriminator(:DelegateRequest), do: 2
  def discriminator(:Disconnect), do: 3
  def discriminator(:Authenticate), do: 4
  def discriminator(:StreamChunk), do: 5

  @doc "Variant atom for an integer discriminator."
  @spec variant_atom(non_neg_integer()) :: atom() | nil
  def variant_atom(0), do: :NONE
  def variant_atom(1), do: :ContractRequest
  def variant_atom(2), do: :DelegateRequest
  def variant_atom(3), do: :Disconnect
  def variant_atom(4), do: :Authenticate
  def variant_atom(5), do: :StreamChunk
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
    do: {:ContractRequest, FreenetEx.Wire.ClientRequest.ContractRequest.decode_at(buf, abs_pos)}

  def decode_variant(buf, 2, abs_pos),
    do: {:DelegateRequest, FreenetEx.Wire.ClientRequest.DelegateRequest.decode_at(buf, abs_pos)}

  def decode_variant(buf, 3, abs_pos),
    do: {:Disconnect, FreenetEx.Wire.ClientRequest.Disconnect.decode_at(buf, abs_pos)}

  def decode_variant(buf, 4, abs_pos),
    do: {:Authenticate, FreenetEx.Wire.ClientRequest.Authenticate.decode_at(buf, abs_pos)}

  def decode_variant(buf, 5, abs_pos),
    do: {:StreamChunk, FreenetEx.Wire.ClientRequest.StreamChunk.decode_at(buf, abs_pos)}

  def decode_variant(_buf, disc, _abs_pos), do: {:unknown_variant, disc}

  @doc """
  Build a variant value into the builder. Returns `{builder, addr}`.
  For `:NONE`, returns `{builder, nil}`.
  """
  def build_variant(b, :NONE, _value), do: {b, nil}

  def build_variant(b, :ContractRequest, value),
    do: FreenetEx.Wire.ClientRequest.ContractRequest.build(b, value)

  def build_variant(b, :DelegateRequest, value),
    do: FreenetEx.Wire.ClientRequest.DelegateRequest.build(b, value)

  def build_variant(b, :Disconnect, value),
    do: FreenetEx.Wire.ClientRequest.Disconnect.build(b, value)

  def build_variant(b, :Authenticate, value),
    do: FreenetEx.Wire.ClientRequest.Authenticate.build(b, value)

  def build_variant(b, :StreamChunk, value),
    do: FreenetEx.Wire.ClientRequest.StreamChunk.build(b, value)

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

  def __to_json_value__({:ContractRequest, value}),
    do: FreenetEx.Wire.ClientRequest.ContractRequest.__to_json_map__(value)

  def __to_json_value__({:DelegateRequest, value}),
    do: FreenetEx.Wire.ClientRequest.DelegateRequest.__to_json_map__(value)

  def __to_json_value__({:Disconnect, value}),
    do: FreenetEx.Wire.ClientRequest.Disconnect.__to_json_map__(value)

  def __to_json_value__({:Authenticate, value}),
    do: FreenetEx.Wire.ClientRequest.Authenticate.__to_json_map__(value)

  def __to_json_value__({:StreamChunk, value}),
    do: FreenetEx.Wire.ClientRequest.StreamChunk.__to_json_map__(value)

  @doc false
  def __from_json__(nil, _value), do: nil
  def __from_json__("NONE", _value), do: nil

  def __from_json__("ContractRequest", value),
    do: {:ContractRequest, FreenetEx.Wire.ClientRequest.ContractRequest.__from_json_map__(value)}

  def __from_json__("DelegateRequest", value),
    do: {:DelegateRequest, FreenetEx.Wire.ClientRequest.DelegateRequest.__from_json_map__(value)}

  def __from_json__("Disconnect", value),
    do: {:Disconnect, FreenetEx.Wire.ClientRequest.Disconnect.__from_json_map__(value)}

  def __from_json__("Authenticate", value),
    do: {:Authenticate, FreenetEx.Wire.ClientRequest.Authenticate.__from_json_map__(value)}

  def __from_json__("StreamChunk", value),
    do: {:StreamChunk, FreenetEx.Wire.ClientRequest.StreamChunk.__from_json_map__(value)}

  @doc false
  def __verify_variant__(_buf, 0, _abs_pos, _depth), do: :ok

  def __verify_variant__(buf, 1, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.ContractRequest.__verify_at__(buf, abs_pos, depth),
        :ContractRequest
      )

  def __verify_variant__(buf, 2, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.DelegateRequest.__verify_at__(buf, abs_pos, depth),
        :DelegateRequest
      )

  def __verify_variant__(buf, 3, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.Disconnect.__verify_at__(buf, abs_pos, depth),
        :Disconnect
      )

  def __verify_variant__(buf, 4, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.Authenticate.__verify_at__(buf, abs_pos, depth),
        :Authenticate
      )

  def __verify_variant__(buf, 5, abs_pos, depth),
    do:
      Wire.verify_path(
        FreenetEx.Wire.ClientRequest.StreamChunk.__verify_at__(buf, abs_pos, depth),
        :StreamChunk
      )

  def __verify_variant__(_buf, disc, _abs_pos, _depth),
    do: {:error, {:unknown_union_variant, disc}, []}
end
