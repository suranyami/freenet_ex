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

  ## Status

  This library is at the **wire codec** stage. The `FreenetEx.Wire.*` modules
  are generated from Freenet's published FlatBuffers schemas and are tested for
  round-trip correctness; the WebSocket transport and the user-facing client
  are in progress. Check the README before depending on it.

  ## Byte fields

  The generated codec models Freenet's `[ubyte]` fields as lists of 0..255
  integers, matching the generated code. `bin_to_wire/1` and `wire_to_bin/1`
  convert at the boundary, so callers can stay in binaries:

      iex> FreenetEx.wire_to_bin(FreenetEx.bin_to_wire(<<1, 2, 3>>))
      <<1, 2, 3>>

  """

  @doc """
  Convert a binary into the list-of-bytes form the generated wire codec expects.
  """
  @spec bin_to_wire(binary()) :: [0..255]
  def bin_to_wire(bin) when is_binary(bin), do: :binary.bin_to_list(bin)

  @doc """
  Convert a list-of-bytes field returned by the wire codec back into a binary.

  Passes `nil` through unchanged, which is how the codec represents an absent
  optional field.
  """
  @spec wire_to_bin([0..255] | nil) :: binary() | nil
  def wire_to_bin(nil), do: nil
  def wire_to_bin(list) when is_list(list), do: :erlang.list_to_binary(list)
end
