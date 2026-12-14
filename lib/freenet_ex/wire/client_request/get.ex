defmodule FreenetEx.Wire.ClientRequest.Get do
  @moduledoc "Generated from FlatBuffers table client_request.Get. Do not edit."

  alias FreenetEx.Wire.Helper, as: Wire

  defstruct key: nil, fetch_contract: false, subscribe: false, blocking_subscribe: false

  @type t :: %__MODULE__{
          key: FreenetEx.Wire.ClientRequest.ContractKey.t() | nil,
          fetch_contract: boolean(),
          subscribe: boolean(),
          blocking_subscribe: boolean()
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
      fetch_contract: decode_field_fetch_contract(buf, pos),
      subscribe: decode_field_subscribe(buf, pos),
      blocking_subscribe: decode_field_blocking_subscribe(buf, pos)
    }
  end

  @doc "Build this table inside an existing builder. Returns `{builder, addr}`."
  def build(builder, value) when is_map(value) do
    Enum.each([:key], fn name ->
      case Map.get(value, name) do
        nil -> throw({:flatbuf_required, name})
        _ -> :ok
      end
    end)

    b = builder

    {b, addr_key} =
      case Map.get(value, :key) do
        nil -> {b, nil}
        v -> FreenetEx.Wire.ClientRequest.ContractKey.build(b, v)
      end

    b = Wire.start_table(b)

    b =
      Wire.add_field_scalar(
        b,
        10,
        Wire.check_scalar!(
          Map.get(value, :blocking_subscribe, false),
          :bool,
          :blocking_subscribe
        ),
        false,
        &Wire.push_bool/2
      )

    b =
      Wire.add_field_scalar(
        b,
        8,
        Wire.check_scalar!(Map.get(value, :subscribe, false), :bool, :subscribe),
        false,
        &Wire.push_bool/2
      )

    b =
      Wire.add_field_scalar(
        b,
        6,
        Wire.check_scalar!(Map.get(value, :fetch_contract, false), :bool, :fetch_contract),
        false,
        &Wire.push_bool/2
      )

    b = Wire.add_field_offset(b, 4, addr_key)
    Wire.end_table(b)
  end

  @doc false
  def __to_json_map__(value) when is_map(value) do
    Map.new([
      {"key",
       if(Map.get(value, :key) == nil,
         do: nil,
         else: FreenetEx.Wire.ClientRequest.ContractKey.__to_json_map__(Map.get(value, :key))
       )},
      {"fetch_contract", Map.get(value, :fetch_contract)},
      {"subscribe", Map.get(value, :subscribe)},
      {"blocking_subscribe", Map.get(value, :blocking_subscribe)}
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
          else: FreenetEx.Wire.ClientRequest.ContractKey.__from_json_map__(Map.get(map, "key"))
        ),
      fetch_contract: Map.get(map, "fetch_contract"),
      subscribe: Map.get(map, "subscribe"),
      blocking_subscribe: Map.get(map, "blocking_subscribe")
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
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 4) do
                   0 ->
                     :ok

                   o ->
                     with :ok <- Wire.verify_inline_field(inline_size, o, 4),
                          {:ok, abs_pos} <- Wire.verify_follow_uoffset(buf, pos + o) do
                       FreenetEx.Wire.ClientRequest.ContractKey.__verify_at__(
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
                   0 -> :ok
                   o -> Wire.verify_inline_field(inline_size, o, 1)
                 end,
                 :fetch_contract
               ),
             :ok <-
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 8) do
                   0 -> :ok
                   o -> Wire.verify_inline_field(inline_size, o, 1)
                 end,
                 :subscribe
               ),
             :ok <-
               Wire.verify_path(
                 case Wire.read_vtable_field(buf, pos, 10) do
                   0 -> :ok
                   o -> Wire.verify_inline_field(inline_size, o, 1)
                 end,
                 :blocking_subscribe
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
        FreenetEx.Wire.ClientRequest.ContractKey.decode_at(buf, Wire.follow_uoffset(buf, pos + o))
    end
  end

  @doc "Read field `fetch_contract` from a table at position `pos`. Returns the field value or its default."
  def decode_field_fetch_contract(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 6) do
      0 -> false
      o -> Wire.read_bool(buf, pos + o)
    end
  end

  @doc "Read field `subscribe` from a table at position `pos`. Returns the field value or its default."
  def decode_field_subscribe(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 8) do
      0 -> false
      o -> Wire.read_bool(buf, pos + o)
    end
  end

  @doc "Read field `blocking_subscribe` from a table at position `pos`. Returns the field value or its default."
  def decode_field_blocking_subscribe(buf, pos) do
    case Wire.read_vtable_field(buf, pos, 10) do
      0 -> false
      o -> Wire.read_bool(buf, pos + o)
    end
  end
end
