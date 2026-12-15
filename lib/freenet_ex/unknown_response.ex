defmodule FreenetEx.UnknownResponse do
  @moduledoc """
  A response this library does not model yet.

  Deliberately a value rather than an error: the node answers frames we have not
  wrapped — delegate messages, stream chunks, subscription notifications — and a
  caller using the low-level `FreenetEx.Client.request/3` should still get the
  payload instead of a refusal. `type` is the node's own variant name.
  """

  @enforce_keys [:type, :payload]
  defstruct [:type, :payload]

  @typedoc "`type` is a variant name such as `\"host_response.DelegateResponse\"`."
  @type t :: %__MODULE__{type: binary() | nil, payload: map()}
end
