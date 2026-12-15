defmodule FreenetEx.PutResponse do
  @moduledoc """
  The node's acknowledgement of a `Put`.

  It carries the key the state was stored under. A successful `Put` says the node
  accepted the state, not that the rest of the network has it yet.
  """

  @enforce_keys [:key]
  defstruct [:key]

  @type t :: %__MODULE__{key: FreenetEx.ContractKey.t()}
end
