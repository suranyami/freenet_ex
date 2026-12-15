defmodule FreenetEx do
  @moduledoc """
  Elixir client for a [Freenet](https://freenet.org) node's local client API.

  Freenet is a peer-to-peer platform: applications are WebAssembly that runs
  across the network, with no servers to operate. A local node exposes a
  privileged HTTP/WebSocket API on loopback (`127.0.0.1:7509` by default) which
  this library speaks.

  > #### Privileged surface {: .warning}
  >
  > Anything that can reach that port can read and write contract state, drive
  > delegates and use this node's key material. There is no per-connection
  > authentication. Treat it like SSH, not like a web page.

  ## Shape of the API

  One connection is one `FreenetEx.Client` process, started under your own
  supervision tree:

      children = [
        {FreenetEx.Client, name: MyNode}
      ]

      {:ok, %FreenetEx.GetResponse{state: state}} = FreenetEx.Client.get(MyNode, instance_id)

  ## Errors are values

  Every function that can fail returns `{:ok, value}` or `{:error, reason}`. No
  function raises on bad input or on a bad frame from the node — a truncated
  buffer off a socket is an error tuple, not an exception. The one place that
  could raise is the FlatBuffers codec, and it is confined to
  `FreenetEx.Wire.Codec`.

  ## Byte fields are binaries

  Instance ids, state, WASM and code hashes are binaries everywhere in this API.
  The wire's list-of-bytes form never escapes `FreenetEx.Wire`.
  """

  @typedoc """
  A decoded response from the node.

  Frames this library does not model yet come back as
  `FreenetEx.UnknownResponse` rather than as an error, so a caller can still see
  the payload.
  """
  @type response ::
          FreenetEx.GetResponse.t()
          | FreenetEx.PutResponse.t()
          | FreenetEx.NotFound.t()
          | FreenetEx.Error.t()
          | FreenetEx.UnknownResponse.t()
end
