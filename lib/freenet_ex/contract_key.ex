defmodule FreenetEx.ContractKey do
  @moduledoc """
  A contract's key.

  The instance id is the contract's address: 32 bytes, derived from the contract's
  code and parameters, so the same code with the same parameters always has the
  same instance id no matter who publishes it.

  `code` is the optional contract-code hash. A key with no `code` still addresses
  the contract; supplying it lets the node verify it fetched the right WASM.

  Keys are binaries here. The wire codec's list-of-bytes form never escapes
  `FreenetEx.Wire`.
  """

  @enforce_keys [:instance]
  defstruct [:instance, :code]

  @typedoc "A contract key. `instance` is exactly 32 bytes."
  @type t :: %__MODULE__{instance: <<_::256>>, code: binary() | nil}

  @doc """
  Build a key from a 32-byte instance id and an optional code hash.

      iex> {:ok, key} = FreenetEx.ContractKey.new(<<0::256>>)
      iex> key.instance
      <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0>>
      iex> key.code
      nil
      iex> FreenetEx.ContractKey.new("too short")
      {:error, {:invalid_instance_id, "too short"}}

  """
  @spec new(binary(), binary() | nil) :: {:ok, t()} | {:error, term()}
  def new(instance, code \\ nil)

  def new(instance, code) when is_binary(instance) and byte_size(instance) == 32 and (is_nil(code) or is_binary(code)) do
    {:ok, %__MODULE__{instance: instance, code: code}}
  end

  def new(instance, _code), do: {:error, {:invalid_instance_id, instance}}

  @doc """
  Accept either an existing key or a bare 32-byte instance id.

  The convenience for callers who pass whatever they were given; both paths end in
  a tagged tuple, so a bad argument is a value rather than an exception.
  """
  @spec fetch(t() | binary()) :: {:ok, t()} | {:error, term()}
  def fetch(%__MODULE__{} = key), do: {:ok, key}
  def fetch(instance) when is_binary(instance), do: new(instance)
  def fetch(other), do: {:error, {:invalid_key, other}}
end
