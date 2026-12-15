defmodule FreenetEx.Error do
  @moduledoc """
  The node rejected the request and said why.

  The message is the node's own text, passed through unchanged. It is a string,
  not an atom, because inventing a closed set of reasons for someone else's
  server would be a guarantee we cannot keep.
  """

  @enforce_keys [:message]
  defstruct [:message]

  @type t :: %__MODULE__{message: binary()}
end
