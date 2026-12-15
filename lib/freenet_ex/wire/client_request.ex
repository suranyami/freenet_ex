defmodule FreenetEx.Wire.ClientRequest do
  @moduledoc """
  Client-to-node frames.

  `use Flatbuffer` compiles `client_request.fbs` into this module at compile time:
  `to_binary/1` and `read/1` are schema-specialised, and no generated `.ex` files
  exist to commit, lint or drift. The schema path is absolute and relative to this
  file, so it resolves in this repo *and* when this package is compiled as a
  dependency (where the working directory is the parent project).

  The builders return tagged tuples, not maps: a caller should never have to know
  the wire's union shape or that byte vectors are lists.
  """

  alias FreenetEx.{ContractKey, Wire.Bytes, Wire.Codec}

  # The schema is loaded at compile time from an ABSOLUTE path derived from this
  # file's location. `use Flatbuffer` would take `path:` as a literal and resolve
  # it against the working directory — which is the *consumer's* project root when
  # this package is compiled as a dependency. This form is cwd-independent.
  @schema_dir Path.expand("../../../priv/fbs/derived", __DIR__)
  @external_resource Path.join(@schema_dir, "client_request.fbs")
  @external_resource Path.join(@schema_dir, "common.fbs")

  @schema (
            dir = @schema_dir

            case Flatbuffer.Schema.from_file("client_request.fbs",
                   resolver: &File.read(Path.join(dir, &1))
                 ) do
              {:ok, schema} -> schema
              {:error, reason} -> raise CompileError, description: "cannot load client_request.fbs: #{inspect(reason)}"
            end
          )

  @doc false
  def schema, do: @schema

  @doc false
  def to_binary(%{} = value), do: Flatbuffer.to_binary(value, @schema)

  @doc false
  def read(buffer), do: Flatbuffer.read(buffer, @schema)

  # The generated code names union variants by their fully-qualified schema name.
  @contract_request "client_request.ContractRequest"
  @get_variant "client_request.Get"
  @subscribe_variant "client_request.Subscribe"

  @doc """
  A `Get` request for `key`.

  ## Options

    * `:fetch_contract` — ask for the contract's WASM as well. Default `false`.
    * `:subscribe` — subscribe to later updates of this contract. Default `false`.
    * `:blocking_subscribe` — keep the subscriber pinned on the network.
      Default `false`.

  """
  @spec get_frame(ContractKey.t(), keyword()) :: {:ok, binary()} | {:error, term()}
  def get_frame(%ContractKey{} = key, opts \\ []) do
    encode_contract_request(@get_variant, %{
      key: key_map(key),
      fetch_contract: Keyword.get(opts, :fetch_contract, false),
      subscribe: Keyword.get(opts, :subscribe, false),
      blocking_subscribe: Keyword.get(opts, :blocking_subscribe, false)
    })
  end

  @doc """
  A `Subscribe` request for `key`, optionally carrying the summary a node uses to
  decide whether it has anything new to send.
  """
  @spec subscribe_frame(ContractKey.t(), binary() | nil) :: {:ok, binary()} | {:error, term()}
  def subscribe_frame(%ContractKey{} = key, summary \\ nil) do
    encode_contract_request(@subscribe_variant, %{
      key: key_map(key),
      summary: Bytes.to_list(summary)
    })
  end

  defp encode_contract_request(variant, payload) do
    Codec.encode(__MODULE__, %{
      client_request_type: @contract_request,
      client_request: %{
        contract_request_type: variant,
        contract_request: payload
      }
    })
  end

  defp key_map(%ContractKey{instance: instance, code: code}) do
    %{instance: %{data: Bytes.to_list(instance)}, code: Bytes.to_list(code)}
  end
end
