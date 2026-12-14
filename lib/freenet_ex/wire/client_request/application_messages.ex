defmodule FreenetEx.Wire.ClientRequest.ApplicationMessages do
  @moduledoc "Generated from FlatBuffers table client_request.ApplicationMessages. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  defstruct key: nil, params: [], inbound: []

  @type t :: %__MODULE__{
          key: FreenetEx.Wire.ClientRequest.DelegateKey.t() | nil,
          params: [integer() | nil],
          inbound: [FreenetEx.Wire.ClientRequest.InboundDelegateMsg.t() | nil]
        }

  @doc """
  Decode a buffer whose root is this table.

  Returns `{:ok, t()}` on success or `{:error, {:malformed_buffer, exception}}`
  if the buffer is truncated or has out-of-range offsets. Other
  exceptions (programmer bugs in the caller, etc.) propagate. For
  untrusted input, call `verify/2` first.
  """
  @spec decode(binary()) :: {:ok, t()} | {:error, {:malformed_buffer, Exception.t()}}
  def decode(buf) when is_binary(buf) do
    try do
      {:ok, decode_at(buf, Wire.root_table_pos(buf))}
    rescue
      e in [MatchError, ArgumentError, FunctionClauseError] ->
        {:error, {:malformed_buffer, e}}
    end
  end

  @doc """
  Decode a size-prefixed buffer whose root is this table.

  The leading 4-byte little-endian size is stripped; the remainder is
  decoded as a standard buffer.
  """
  @spec decode_size_prefixed(binary()) :: {:ok, t()} | {:error, term()}
  def decode_size_prefixed(<<size::little-32, rest::binary>>) when byte_size(rest) >= size do
    decode(binary_part(rest, 0, size))
  end

  def decode_size_prefixed(buf) when is_binary(buf) do
    {:error, :truncated_size_prefix}
  end

  @doc "Encode a value to a complete buffer with this table as the root."
  @spec encode(t() | map()) :: {:ok, binary()} | {:error, term()}
  def encode(value) when is_map(value) do
    try do
      builder = Wire.new_builder()
      {builder, root_addr} = build(builder, value)
      builder = Wire.finish(builder, root_addr, [])
      {:ok, Wire.to_binary(builder)}
    catch
      {:flatbuf_required, _} = err -> {:error, err}
      {:scalar_out_of_range, _, _, _} = err -> {:error, err}
      {:invalid_scalar, _, _, _} = err -> {:error, err}
    end
  end

  @doc "Encode the value with a leading 4-byte size prefix."
  @spec encode_size_prefixed(t() | map()) :: {:ok, binary()} | {:error, term()}
  def encode_size_prefixed(value) when is_map(value) do
    try do
      builder = Wire.new_builder()
      {builder, root_addr} = build(builder, value)
      builder = Wire.finish(builder, root_addr, size_prefix: true)
      {:ok, Wire.to_binary(builder)}
    catch
      {:flatbuf_required, _} = err -> {:error, err}
      {:scalar_out_of_range, _, _, _} = err -> {:error, err}
      {:invalid_scalar, _, _, _} = err -> {:error, err}
    end
  end

  @doc "Encode this table as a JSON string (flatc-compatible shape)."
  @spec to_json(t() | map()) :: binary()
  def to_json(value) when is_map(value) do
    value |> __to_json_map__() |> JSON.encode!() |> IO.iodata_to_binary()
  end

  @doc "Decode a JSON string into this table's struct."
  @spec from_json(binary()) :: {:ok, t()} | {:error, term()}
  def from_json(json) when is_binary(json) do
    case JSON.decode(json) do
      {:ok, map} -> {:ok, __from_json_map__(map)}
      err -> err
    end
  end

  @doc "Decode a table at absolute position `pos` within `buf`."
  @spec decode_at(binary(), non_neg_integer()) :: t()
  def decode_at(buf, pos) do
    %__MODULE__{
      key: decode_field_key(buf, pos),
      params: decode_field_params(buf, pos),
      inbound: decode_field_inbound(buf, pos)
    }
  end

  @doc "Build this table inside an existing builder. Returns `{builder, addr}`."
  def build(builder, value) when is_map(value) do
    Enum.each([:key, :params, :inbound], fn name ->
      case Map.get(value, name) do
        nil -> throw({:flatbuf_required, name})
        _ -> :ok
      end
    end)

    b = builder

    {b, addr_key} =
      case Map.get(value, :key) do
        nil -> {b, nil}
        v -> FreenetEx.Wire.ClientRequest.DelegateKey.build(b, v)
      end

    {b, addr_params} =
      case Map.get(value, :params) do
        nil ->
          {b, nil}

        list when is_list(list) ->
          list = Enum.map(list, &Wire.check_scalar!(&1, :u8, :params))
          Wire.create_scalar_vector(b, list, 1, 1, &Wire.push_u8/2)
      end

    {b, addr_inbound} =
      case Map.get(value, :inbound) do
        nil ->
          {b, nil}

        list when is_list(list) ->
          list = list

          {addrs, b} =
            Enum.map_reduce(list, b, fn item, acc ->
              {acc2, a} = FreenetEx.Wire.ClientRequest.InboundDelegateMsg.build(acc, item)
              {a, acc2}
            end)

          Wire.create_offset_vector(b, addrs)
      end

    b = Wire.start_table(b)
    b = Wire.add_field_offset(b, 8, addr_inbound)
    b = Wire.add_field_offset(b, 6, addr_params)
    b = Wire.add_field_offset(b, 4, addr_key)
    Wire.end_table(b)
  end

  @doc false
  def __to_json_map__(value) when is_map(value) do
    Map.new([
      {"key",
       if(Map.get(value, :key) == nil,
         do: nil,
         else: FreenetEx.Wire.ClientRequest.DelegateKey.__to_json_map__(Map.get(value, :key))
       )},
      {"params", Enum.map(Map.get(value, :params) || [], fn v -> v end)},
      {"inbound",
       Enum.map(Map.get(value, :inbound) || [], fn v ->
         if(v == nil,
           do: nil,
           else: FreenetEx.Wire.ClientRequest.InboundDelegateMsg.__to_json_map__(v)
         )
       end)}
    ])
    |> Map.reject(fn {k, v} ->
      (v == nil or v == []) and k not in []
    end)
  end

  @doc false
  def __from_json_map__(map) when is_map(map) do
    %__MODULE__{
      key:
        if(Map.get(map, "key") == nil,
          do: nil,
          else: FreenetEx.Wire.ClientRequest.DelegateKey.__from_json_map__(Map.get(map, "key"))
        ),
      params: Enum.map(Map.get(map, "params") || [], fn v -> v end),
      inbound:
        Enum.map(Map.get(map, "inbound") || [], fn v ->
          if(v == nil,
            do: nil,
            else: FreenetEx.Wire.ClientRequest.InboundDelegateMsg.__from_json_map__(v)
          )
        end)
    }
  end

  @doc """
  Structurally verify a buffer claimed to be this table.

  Checks every offset is within the buffer, vtables are well-formed,
  strings have their null terminator, vectors don't claim to extend
  past the buffer, required fields are present, and sub-tables are
  recursively verified up to `:max_depth` levels deep. Returns `:ok`
  on success, `{:error, reason, path}` on the first problem
  encountered.

  `path` is a root-first list locating the failing field: field
  atoms, vector indices (integers), and union variant atoms. The
  path starts at this table's first field — the root table itself
  contributes no leading segment. Failures detected before any
  field is reached (buffer too small, bad root offset, bad vtable)
  carry the empty path `[]`.

  ## Options

    * `:max_depth` — how many levels of nested tables/union values
      to follow before failing with reason `:depth_exceeded`
      (default: 64).
  """
  @spec verify(binary(), keyword()) ::
          :ok | {:error, term(), [atom() | non_neg_integer()]}
  def verify(buf, opts \\ []) when is_binary(buf) do
    max_depth = Keyword.get(opts, :max_depth, 64)

    with :ok <- Wire.verify_size(buf, 4),
         {:ok, root_pos} <- Wire.verify_follow_uoffset(buf, 0) do
      __verify_at__(buf, root_pos, max_depth)
    else
      {:error, reason} -> {:error, reason, []}
    end
  end

  @doc """
  Verify a size-prefixed buffer claimed to be this table.

  Validates the leading u32 size, then runs `verify/2` on the body
  (same options, same `:ok | {:error, reason, path}` contract).
  """
  @spec verify_size_prefixed(binary(), keyword()) ::
          :ok | {:error, term(), [atom() | non_neg_integer()]}
  def verify_size_prefixed(buf, opts \\ [])

  def verify_size_prefixed(<<size::little-32, rest::binary>>, opts)
      when byte_size(rest) == size do
    verify(rest, opts)
  end

  def verify_size_prefixed(<<size::little-32, rest::binary>>, _opts) do
    {:error, {:size_prefix_mismatch, size, byte_size(rest)}, []}
  end

  def verify_size_prefixed(buf, _opts) when is_binary(buf) do
    {:error, {:buffer_too_small, 4}, []}
  end

  @doc false
  def __verify_at__(_buf, _pos, 0), do: {:error, :depth_exceeded, []}

  def __verify_at__(buf, pos, depth) do
    case Wire.verify_table_header(buf, pos) do
      {:ok, _vt_pos, _vt_size, inline_size} ->
        with :ok <-
               if(Wire.read_vtable_field(buf, pos, 4) == 0,
                 do: {:error, {:missing_required, :key}, [:key]},
                 else: :ok
               ),
             :ok <-
               if(Wire.read_vtable_field(buf, pos, 6) == 0,
                 do: {:error, {:missing_required, :params}, [:params]},
                 else: :ok
               ),
             :ok <-
               if(Wire.read_vtable_field(buf, pos, 8) == 0,
                 do: {:error, {:missing_required, :inbound}, [:inbound]},
                 else: :ok
               ),
             :ok <-
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 4) do
                   0 ->
                     :ok

                   o ->
                     with :ok <- Wire.verify_inline_field(inline_size, o, 4),
                          {:ok, abs_pos} <- Wire.verify_follow_uoffset(buf, pos + o) do
                       FreenetEx.Wire.ClientRequest.DelegateKey.__verify_at__(
                         buf,
                         abs_pos,
                         depth - 1
                       )
                     end
                 end,
                 :key
               ),
             :ok <-
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 6) do
                   0 ->
                     :ok

                   o ->
                     with :ok <- Wire.verify_inline_field(inline_size, o, 4),
                          {:ok, vec_pos} <- Wire.verify_follow_uoffset(buf, pos + o),
                          {:ok, count} <- Wire.verify_vector_at(buf, vec_pos, 1) do
                       Enum.reduce_while(0..(count - 1)//1, :ok, fn i, _acc ->
                         elem_pos = Wire.vector_elem_pos(vec_pos, i, 1)

                         case Wire.verify_bounds(buf, elem_pos, 1) do
                           :ok -> {:cont, :ok}
                           err -> {:halt, Wire.verify_path(err, i)}
                         end
                       end)
                     end
                 end,
                 :params
               ),
             :ok <-
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 8) do
                   0 ->
                     :ok

                   o ->
                     with :ok <- Wire.verify_inline_field(inline_size, o, 4),
                          {:ok, vec_pos} <- Wire.verify_follow_uoffset(buf, pos + o),
                          {:ok, count} <- Wire.verify_vector_at(buf, vec_pos, 4) do
                       Enum.reduce_while(0..(count - 1)//1, :ok, fn i, _acc ->
                         elem_pos = Wire.vector_elem_pos(vec_pos, i, 4)

                         case (case Wire.verify_follow_uoffset(buf, elem_pos) do
                                 {:ok, tp} ->
                                   FreenetEx.Wire.ClientRequest.InboundDelegateMsg.__verify_at__(
                                     buf,
                                     tp,
                                     depth - 1
                                   )

                                 e ->
                                   e
                               end) do
                           :ok -> {:cont, :ok}
                           err -> {:halt, Wire.verify_path(err, i)}
                         end
                       end)
                     end
                 end,
                 :inbound
               ) do
          :ok
        end

      {:error, reason} ->
        {:error, reason, []}
    end
  end

  @doc "Read field `key` from a table at position `pos`. Returns the field value or its default."
  def decode_field_key(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 4) do
      0 ->
        nil

      o ->
        FreenetEx.Wire.ClientRequest.DelegateKey.decode_at(buf, Wire.follow_uoffset(buf, pos + o))
    end
  end

  @doc "Read field `params` from a table at position `pos`. Returns the field value or its default."
  def decode_field_params(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 6) do
      0 ->
        []

      o ->
        abs = Wire.follow_uoffset(buf, pos + o)
        count = Wire.read_vector_count(buf, abs)

        if count == 0 do
          []
        else
          for i <- 0..(count - 1) do
            Wire.read_u8(buf, Wire.vector_elem_pos(abs, i, 1))
          end
        end
    end
  end

  @doc "Read field `inbound` from a table at position `pos`. Returns the field value or its default."
  def decode_field_inbound(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 8) do
      0 ->
        []

      o ->
        abs = Wire.follow_uoffset(buf, pos + o)
        count = Wire.read_vector_count(buf, abs)

        if count == 0 do
          []
        else
          for i <- 0..(count - 1) do
            FreenetEx.Wire.ClientRequest.InboundDelegateMsg.decode_at(
              buf,
              Wire.follow_uoffset(buf, Wire.vector_elem_pos(abs, i, 4))
            )
          end
        end
    end
  end
end
