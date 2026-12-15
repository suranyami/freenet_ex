defmodule FreenetEx.ArchitectureTest do
  @moduledoc """
  The dependency rule, enforced by the build.

  An architecture that lives only in a document drifts the first time someone is
  in a hurry. These assertions are cheap, run in milliseconds, and name the layer
  that broke: "Flatbuffer.read called outside the codec" is a better error than a
  reviewer's memory.

  Each test states the rule it protects, so a failure explains itself. The rules
  distinguish *compile-time* schema loading from *runtime* encode/decode: the
  first must fail the build, the second must never raise into a caller.
  """

  use ExUnit.Case, async: true

  @lib "lib"
  @wire "#{@lib}/freenet_ex/wire"
  @codec "#{@wire}/codec.ex"
  @bytes "#{@wire}/bytes.ex"

  defp sources, do: Path.wildcard("#{@lib}/**/*.ex")

  defp offenders(pattern, allowed) do
    sources()
    |> Enum.reject(&(&1 in allowed))
    |> Enum.filter(&(File.read!(&1) =~ pattern))
  end

  test "only the codec calls the codec's runtime API" do
    # to_binary/1 throws on a value that does not match the schema, and read/1 can
    # raise on a truncated buffer — which is exactly what a socket delivers.
    # FreenetEx.Wire.Codec converts both to tagged tuples, which is what lets
    # every other module avoid `try`.
    pattern = ~r/\bFlatbuffer\.(to_binary|to_iolist|read|read!|get|fetch)[(!]/

    assert offenders(pattern, [@codec]) == [],
           "call FreenetEx.Wire.Codec instead of Flatbuffer's runtime API"
  end

  test "schemas are loaded only inside the wire layer, and only at compile time" do
    # Loading a schema is a build-time concern: it must fail compilation rather
    # than ship a codec that cannot parse its own protocol.
    pattern = ~r/\bFlatbuffer\.Schema\./

    paths = offenders(pattern, [])

    assert Enum.all?(paths, &String.starts_with?(&1, @wire)),
           "schema loading belongs under #{@wire}, got: #{inspect(paths)}"
  end

  test "only the wire layer converts byte vectors" do
    # FlatBuffers models `[ubyte]` as lists of integers. Above the wire layer, byte
    # fields are binaries — that is the API's promise.
    assert offenders(~r/:binary\.bin_to_list|:erlang\.list_to_binary/, [@bytes]) == [],
           "byte-vector conversion belongs in #{@bytes}"
  end

  test "library code does not print" do
    # A library logs or returns. Printing bypasses the caller's log configuration
    # and is invisible in production.
    assert offenders(~r/^\s*IO\.(puts|inspect|warn)/m, []) == [],
           "use Logger, or return the value to the caller"
  end

  test "a public function raises only where it says so" do
    # Every public function returns {:ok, _} | {:error, _}. The one permitted raise
    # is compile-time schema loading, and it must fail the build loudly rather than
    # silently ship a broken codec.
    outside_wire =
      sources()
      |> Enum.reject(&String.starts_with?(&1, @wire))
      |> Enum.filter(&(File.read!(&1) =~ ~r/^\s*(raise|throw)\b/m))

    assert outside_wire == [],
           "a public function raises; return {:error, reason} or name it with a `!`"

    for path <- Path.wildcard("#{@wire}/**/*.ex"), path != @codec do
      source = File.read!(path)
      stripped = Regex.replace(~r/raise CompileError/, source, "")

      refute stripped =~ ~r/^\s*(raise|throw)\b/m,
             "#{path} raises something other than CompileError; runtime failures are error tuples"
    end
  end
end
