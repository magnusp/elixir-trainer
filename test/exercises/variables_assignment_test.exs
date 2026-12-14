defmodule ElixirTrainer.Exercises.VariablesAssignmentTest do
  use ExUnit.Case, async: true

  alias ElixirTrainer.Exercises.VariablesAssignment

  describe "swap/1" do
    test "swaps two different values" do
      assert VariablesAssignment.swap({1, 2}) == {2, 1}
    end

    test "swaps values of different types" do
      assert VariablesAssignment.swap({:atom, "string"}) == {"string", :atom}
    end

    test "swaps nil and false without treating them as missing" do
      assert VariablesAssignment.swap({nil, false}) == {false, nil}
    end

    test "swaps nested terms" do
      left = %{a: [1, 2]}
      right = {:ok, [3]}

      assert VariablesAssignment.swap({left, right}) == {right, left}
    end

    test "handles equal values" do
      assert VariablesAssignment.swap({7, 7}) == {7, 7}
    end
  end

  describe "double_with_original/1" do
    test "returns the original and doubled value for a positive integer" do
      assert VariablesAssignment.double_with_original(5) == {5, 10}
    end

    test "handles zero" do
      assert VariablesAssignment.double_with_original(0) == {0, 0}
    end

    test "handles negative integers" do
      assert VariablesAssignment.double_with_original(-4) == {-4, -8}
    end

    test "handles large integers" do
      value = 1_000_000_000

      assert VariablesAssignment.double_with_original(value) == {value, value * 2}
    end
  end

  describe "first_matches?/2" do
    test "returns true when the first element matches" do
      assert VariablesAssignment.first_matches?(1, [1, 2, 3])
    end

    test "returns false when the first element differs even if a later element matches" do
      refute VariablesAssignment.first_matches?(2, [1, 2, 3])
    end

    test "returns false for an empty list" do
      refute VariablesAssignment.first_matches?(:anything, [])
    end

    test "matches nil and false as expected values" do
      assert VariablesAssignment.first_matches?(nil, [nil, 1])
      assert VariablesAssignment.first_matches?(false, [false])
    end

    test "matches maps and lists structurally" do
      expected = %{a: [1, 2]}

      assert VariablesAssignment.first_matches?(expected, [%{a: [1, 2]}, :other])
      refute VariablesAssignment.first_matches?(expected, [%{a: [1, 3]}, :other])
    end

    test "uses strict pattern matching for numbers" do
      assert VariablesAssignment.first_matches?(1, [1])
      refute VariablesAssignment.first_matches?(1, [1.0])
      refute VariablesAssignment.first_matches?(1.0, [1])
    end

    test "does not rebind the caller's variable" do
      expected = :first

      assert VariablesAssignment.first_matches?(expected, [:first])
      refute VariablesAssignment.first_matches?(expected, [:second])
      assert expected == :first
    end
  end
end
