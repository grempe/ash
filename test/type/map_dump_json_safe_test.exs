defmodule Ash.Test.Type.MapDumpJsonSafeTest do
  @moduledoc """
  Regression test for dump_to_native on :map attributes with constrained
  fields whose native form is a raw binary (uuid_v7, binary).

  :map attributes are stored in JSON columns (jsonb on Postgres,
  JSON-encoded TEXT on SQLite), and SQL data layers JSON-encode the dumped
  map on the way to the database. So the dumped form of a :map must stay
  JSON-encodable.

  On ash 3.24.7 this passes: Ash.Type.Map had no dump_to_native of its
  own, so the casted map (fields in their JSON-safe string forms) passed
  through unchanged.

  On ash >= 3.25.0 this fails: dump_fields/3 dumps each constrained field
  with Ash.Type.dump_to_native/3, so a :uuid_v7 field becomes a raw
  16-byte binary and Jason.encode returns
  {:error, %Jason.EncodeError{message: "invalid byte 0x.. in <<...>>"}}.
  """
  use ExUnit.Case, async: true

  @constraints [
    fields: [
      previous_block_id: [type: :uuid_v7, allow_nil?: false]
    ]
  ]

  test "dumped :map with a :uuid_v7 field stays JSON-encodable" do
    input = %{previous_block_id: Ash.UUIDv7.generate()}

    assert {:ok, casted} = Ash.Type.cast_input(:map, input, @constraints)
    assert {:ok, dumped} = Ash.Type.dump_to_native(:map, casted, @constraints)

    case Jason.encode(dumped) do
      {:ok, _json} ->
        :ok

      {:error, error} ->
        flunk("""
        dumped :map is not JSON-encodable, but :map attributes are stored
        in JSON columns by every SQL data layer.

        dumped map: #{inspect(dumped)}
        encode error: #{Exception.message(error)}
        """)
    end
  end
end
