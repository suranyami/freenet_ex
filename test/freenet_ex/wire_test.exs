defmodule FreenetEx.WireTest do
  @moduledoc """
  Round-trip tests for the generated FlatBuffers wire codec.

  These prove *internal* consistency: a value encoded by the generated encoder
  decodes back to the same value, and the verifier accepts the buffer it
  produced. They do not prove agreement with `freenet-core` — the node itself is
  the reference implementation, and that is what the integration suite (a live
  node over WebSocket) is for.

  The shapes under test are the frames a client actually sends and receives
  first: a `ClientRequest` wrapping a `Get`, and a `HostResponse` wrapping a
  `GetResponse` / `PutResponse`. Both are unions over tables, which is the part
  of the codec most likely to be wrong.
  """

  use ExUnit.Case, async: true

  alias FreenetEx.Wire.ClientRequest.ClientRequest
  alias FreenetEx.Wire.ClientRequest.ClientRequestType
  alias FreenetEx.Wire.ClientRequest.ContractInstanceId
  alias FreenetEx.Wire.ClientRequest.ContractKey
  alias FreenetEx.Wire.ClientRequest.ContractRequest
  alias FreenetEx.Wire.ClientRequest.ContractRequestType
  alias FreenetEx.Wire.ClientRequest.Get
  alias FreenetEx.Wire.HostResponse.ContractInstanceId, as: HostInstanceId
  alias FreenetEx.Wire.HostResponse.ContractKey, as: HostContractKey
  alias FreenetEx.Wire.HostResponse.ContractResponse
  alias FreenetEx.Wire.HostResponse.ContractResponseType
  alias FreenetEx.Wire.HostResponse.GetResponse
  alias FreenetEx.Wire.HostResponse.HostResponse
  alias FreenetEx.Wire.HostResponse.HostResponseType
  alias FreenetEx.Wire.HostResponse.PutResponse

  @instance_id :binary.copy(<<7>>, 32)
  @code_hash :binary.copy(<<0xAB>>, 32)

  defp client_key(code) do
    %ContractKey{
      instance: %ContractInstanceId{data: FreenetEx.bin_to_wire(@instance_id)},
      code: if(code, do: FreenetEx.bin_to_wire(@code_hash))
    }
  end

  defp host_key do
    %HostContractKey{
      instance: %HostInstanceId{data: FreenetEx.bin_to_wire(@instance_id)},
      code: FreenetEx.bin_to_wire(@code_hash)
    }
  end

  defp get_request do
    get = %Get{
      key: client_key(true),
      fetch_contract: true,
      subscribe: true,
      blocking_subscribe: false
    }

    %ClientRequest{
      client_request: {:ContractRequest, %ContractRequest{contract_request: {:Get, get}}}
    }
  end

  describe "ClientRequest" do
    test "a Get request round-trips through the generated codec" do
      assert {:ok, bin} = ClientRequest.encode(get_request())
      assert :ok = ClientRequest.verify(bin)
      assert {:ok, decoded} = ClientRequest.decode(bin)

      assert {:ContractRequest, %ContractRequest{contract_request: {:Get, get}}} =
               decoded.client_request

      assert get.fetch_contract == true
      assert get.subscribe == true
      assert get.blocking_subscribe == false
      assert FreenetEx.wire_to_bin(get.key.instance.data) == @instance_id
      assert FreenetEx.wire_to_bin(get.key.code) == @code_hash
    end

    test "the union discriminators match the fbs enums" do
      assert ClientRequestType.discriminator(:ContractRequest) == 1
      assert ClientRequestType.discriminator(:Authenticate) == 4
      assert ClientRequestType.variant_atom(1) == :ContractRequest
      # Put = 1, Update = 2, Get = 3, Subscribe = 4
      assert ContractRequestType.discriminator(:Get) == 3
    end

    test "an absent optional vector decodes as [], not nil" do
      get = %Get{
        key: client_key(false),
        fetch_contract: false,
        subscribe: false,
        blocking_subscribe: false
      }

      assert {:ok, bin} =
               ClientRequest.encode(%ClientRequest{
                 client_request: {:ContractRequest, %ContractRequest{contract_request: {:Get, get}}}
               })

      assert {:ok, decoded} = ClientRequest.decode(bin)

      assert {:ContractRequest, %ContractRequest{contract_request: {:Get, dg}}} =
               decoded.client_request

      # FlatBuffers cannot distinguish "absent" from "empty": both decode to
      # the default, which for a [ubyte] vector is []. Callers must treat []
      # as absent.
      assert dg.key.code == []
    end
  end

  describe "HostResponse" do
    test "a GetResponse round-trips, including its state byte vector" do
      state = :crypto.strong_rand_bytes(64)

      original = %HostResponse{
        response:
          {:ContractResponse,
           %ContractResponse{
             contract_response: {:GetResponse, %GetResponse{key: host_key(), state: FreenetEx.bin_to_wire(state)}}
           }}
      }

      assert {:ok, bin} = HostResponse.encode(original)
      assert :ok = HostResponse.verify(bin)
      assert {:ok, decoded} = HostResponse.decode(bin)

      assert {:ContractResponse, %ContractResponse{contract_response: {:GetResponse, resp}}} =
               decoded.response

      assert FreenetEx.wire_to_bin(resp.state) == state
      assert FreenetEx.wire_to_bin(resp.key.instance.data) == @instance_id
    end

    test "a PutResponse round-trips (used to confirm a publish)" do
      original = %HostResponse{
        response:
          {:ContractResponse,
           %ContractResponse{
             contract_response: {:PutResponse, %PutResponse{key: host_key()}}
           }}
      }

      assert {:ok, bin} = HostResponse.encode(original)
      assert {:ok, decoded} = HostResponse.decode(bin)

      assert {:ContractResponse, %ContractResponse{contract_response: {:PutResponse, %PutResponse{}}}} =
               decoded.response
    end

    test "a truncated buffer is rejected rather than silently misread" do
      original = %HostResponse{
        response:
          {:ContractResponse,
           %ContractResponse{
             contract_response:
               {:GetResponse, %GetResponse{key: host_key(), state: FreenetEx.bin_to_wire(<<1, 2, 3, 4>>)}}
           }}
      }

      assert {:ok, bin} = HostResponse.encode(original)
      truncated = binary_part(bin, 0, byte_size(bin) - 6)
      # flatbuf's verifier returns {:error, reason, path} — the path is what
      # makes a wire mismatch diagnosable.
      assert {:error, _reason, path} = HostResponse.verify(truncated)
      assert is_list(path)
    end

    test "the host response discriminators match the fbs enums" do
      assert HostResponseType.discriminator(:ContractResponse) == 1
      assert ContractResponseType.discriminator(:GetResponse) == 1
    end
  end
end
