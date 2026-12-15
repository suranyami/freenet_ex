defmodule FreenetEx.GetResponse do
  @moduledoc """
  The node's answer to a `Get`: the contract's current state.

  `state` is the raw contract state as a binary. Interpreting it is the
  contract's business, not the transport's — this library moves bytes and leaves
  the state machine to you.

  `contract` is the contract's WASM, present only when the request asked for it
  with `fetch_contract: true`.
  """

  @enforce_keys [:key, :state]
  defstruct [:key, :contract, :state]

  @type t :: %__MODULE__{
          key: FreenetEx.ContractKey.t(),
          contract: binary() | nil,
          state: binary()
        }
end
