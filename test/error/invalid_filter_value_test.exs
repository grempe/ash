# SPDX-FileCopyrightText: 2019 ash contributors <https://github.com/ash-project/ash/graphs/contributors>
#
# SPDX-License-Identifier: MIT

defmodule Ash.Test.Error.InvalidFilterValueTest do
  use ExUnit.Case, async: true

  alias Ash.Error.Query.InvalidFilterValue

  describe "message/1" do
    test "renders the value, including nil, by default" do
      assert Exception.message(InvalidFilterValue.exception(value: "x")) ==
               "Invalid filter value `\"x\"`."

      assert Exception.message(InvalidFilterValue.exception(value: nil, message: "not allowed")) ==
               "Invalid filter value `nil`: not allowed"
    end

    test "leaves the value out when no_value? is set" do
      assert Exception.message(
               InvalidFilterValue.exception(no_value?: true, message: "does not fit the column")
             ) == "Invalid filter value: does not fit the column"

      assert Exception.message(InvalidFilterValue.exception(no_value?: true)) ==
               "Invalid filter value."
    end

    test "still reports the context when no_value? is set" do
      assert Exception.message(
               InvalidFilterValue.exception(no_value?: true, context: :score, message: "m")
             ) == "Invalid filter value supplied in `:score`: m"
    end

    test "no_value? defaults to false" do
      refute InvalidFilterValue.exception(value: 1).no_value?
    end
  end
end
