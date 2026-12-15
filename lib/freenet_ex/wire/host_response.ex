defmodule FreenetEx.Wire.HostResponse do
  @moduledoc """
  Node-to-client frames, decoded into this library's structs.

  `decode/1` is the only entry point, and it always returns a tagged tuple: the
  node's reply becomes a `FreenetEx.GetResponse`, `FreenetEx.PutResponse`,
  `FreenetEx.NotFound` or `FreenetEx.Error`, or a `FreenetEx.UnknownResponse`
  carrying the raw payload for frames this library does not model yet.

  Variant names are matched as literals in function heads rather than through a
  `case`, so adding a variant is a new clause and nothing else changes.
  """

  alias FreenetEx.{
    ContractKey,
    Error,
    GetResponse,
    NotFound,
    PutResponse,
    UnknownResponse
  }

  alias FreenetEx.Wire.{Bytes, Codec}

  # The schema is loaded at compile time from an ABSOLUTE path derived from this
  # file's location. `use Flatbuffer` would take `path:` as a literal and resolve
  # it against the working directory — which is the *consumer's* project root when
  # this package is compiled as a dependency. This form is cwd-independent.
  @schema_dir Path.expand("../../../priv/fbs/derived", __DIR__)
  @external_resource Path.join(@schema_dir, "host_response.fbs")
  @external_resource Path.join(@schema_dir, "common.fbs")

  @schema (
            dir = @schema_dir

            case Flatbuffer.Schema.from_file("host_response.fbs",
                   resolver: &File.read(Path.join(dir, &1))
                 ) do
              {:ok, schema} -> schema
              {:error, reason} -> raise CompileError, description: "cannot load host_response.fbs: #{inspect(reason)}"
            end
          )

  @doc false
  def schema, do: @schema

  @doc false
  def to_binary(%{} = value), do: Flatbuffer.to_binary(value, @schema)

  @doc false
  def read(buffer), do: Flatbuffer.read(buffer, @schema)

  @contract_response "host_response.ContractResponse"

  @doc """
  Decode one frame from the node.

  The node is a peer, not a trusted server: a truncated or hostile buffer is an
  `{:error, _}`, never an exception.
  """
  @spec decode(iodata()) ::
          {:ok,
           GetResponse.t()
           | PutResponse.t()
           | NotFound.t()
           | Error.t()
           | UnknownResponse.t()}
          | {:error, Codec.error()}
  def decode(buffer) do
    with {:ok, decoded} <- Codec.decode(__MODULE__, buffer) do
      to_struct(decoded)
    end
  end

  ## Contract responses

  defp to_struct(%{
         response_type: @contract_response,
         response: %{
           contract_response_type: "host_response.NotFound",
           contract_response: %{instance_id: %{data: instance_id}}
         }
       }) do
    {:ok, %NotFound{instance_id: Bytes.to_binary(instance_id)}}
  end

  defp to_struct(%{
         response_type: @contract_response,
         response: %{
           contract_response_type: "host_response.GetResponse",
           contract_response: body
         }
       }) do
    with {:ok, key} <- contract_key(Map.get(body, :key)) do
      {:ok,
       %GetResponse{
         key: key,
         contract: contract_wasm(Map.get(body, :contract)),
         state: Bytes.to_binary(Map.get(body, :state))
       }}
    end
  end

  defp to_struct(%{
         response_type: @contract_response,
         response: %{
           contract_response_type: "host_response.PutResponse",
           contract_response: body
         }
       }) do
    with {:ok, key} <- contract_key(Map.get(body, :key)) do
      {:ok, %PutResponse{key: key}}
    end
  end

  ## Everything else

  defp to_struct(%{response_type: "host_response.Error", response: %{msg: message}}) do
    {:ok, %Error{message: message}}
  end

  defp to_struct(%{response_type: "host_response.Ok", response: %{msg: message}}) do
    {:ok, %UnknownResponse{type: "host_response.Ok", payload: %{msg: message}}}
  end

  defp to_struct(decoded) do
    {:ok, %UnknownResponse{type: Map.get(decoded, :response_type), payload: decoded}}
  end

  ## Field helpers — a missing required field is a malformed frame, not a crash

  defp contract_key(%{instance: %{data: instance}} = key) do
    {:ok,
     %ContractKey{
       instance: Bytes.to_binary(instance),
       code: Bytes.to_optional_binary(Map.get(key, :code))
     }}
  end

  defp contract_key(_other), do: {:error, {:decode_failed, :missing_contract_key}}

  defp contract_wasm(%{contract: %{data: %{data: wasm}}}) when is_list(wasm), do: Bytes.to_binary(wasm)
  defp contract_wasm(_other), do: nil
end
