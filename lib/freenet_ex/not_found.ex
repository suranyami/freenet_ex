defmodule FreenetEx.NotFound do
  @moduledoc """
  The node could not find the contract.

  This is the answer to a *network* lookup, not a cache miss: the node runs a
  retry loop across peers before giving up, which takes seconds. `instance_id`
  echoes the request, so a caller can tell which lookup this answers.
  """

  @enforce_keys [:instance_id]
  defstruct [:instance_id]

  @type t :: %__MODULE__{instance_id: <<_::256>>}
end
