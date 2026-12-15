defmodule FreenetEx.Wire.Codec do
  @moduledoc """
  The only place in this library that calls `flatbuffer`'s raising API.

  `flatbuffer` is well tested but not exception-free: `to_binary/1` throws on a
  map that does not match the schema, and `read/1` can raise from deep inside its
  cursor when handed a truncated buffer — which is exactly what a socket can
  deliver. That is a reasonable design for a codec and the wrong contract for a
  library, so the boundary lives here: two functions in, tagged tuples out.

  Everything above this module — the client, the structs, the public API — returns
  `{:ok, _}` or `{:error, _}` and never needs `try`. `FreenetEx.Wire.CodecTest`
  holds the malformed-input cases.
  """

  @typedoc "Why a frame could not be encoded or decoded."
  @type error :: {:encode_failed, term()} | {:decode_failed, term()}

  @doc """
  Encode a value with a wire schema module (anything exposing `schema/0`).
  """
  @spec encode(module(), map()) :: {:ok, binary()} | {:error, error()}
  def encode(schema_module, value) when is_atom(schema_module) and is_map(value) do
    {:ok, Flatbuffer.to_binary(value, schema_module.schema())}
  rescue
    exception -> {:error, {:encode_failed, Exception.message(exception)}}
  catch
    kind, reason -> {:error, {:encode_failed, {kind, reason}}}
  end

  @doc """
  Decode a buffer with a wire schema module (anything exposing `schema/0`).
  """
  @spec decode(module(), iodata()) :: {:ok, map()} | {:error, error()}
  def decode(schema_module, buffer) when is_atom(schema_module) do
    case Flatbuffer.read(buffer, schema_module.schema()) do
      {:ok, decoded} -> {:ok, decoded}
      {:error, reason} -> {:error, {:decode_failed, reason}}
    end
  rescue
    exception -> {:error, {:decode_failed, Exception.message(exception)}}
  catch
    kind, reason -> {:error, {:decode_failed, {kind, reason}}}
  end
end
