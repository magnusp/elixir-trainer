defmodule ElixirTrainer.Exercises.ListsTest do
  use ExUnit.Case, async: true

  alias ElixirTrainer.Exercises.Lists

  describe "my_length/1" do
    test "returns 0 for an empty list" do
      assert Lists.my_length([]) == 0
    end

    test "returns 1 for a single-element list" do
      assert Lists.my_length([:only]) == 1
    end

    test "counts top-level elements only" do
      assert Lists.my_length([1, [2, 3], %{a: 4}, {:ok, 5}]) == 4
    end

    test "does not treat nested list contents as top-level elements" do
      assert Lists.my_length([[], [1], [2, [3]]]) == 3
    end

    test "handles duplicate and falsy elements" do
      assert Lists.my_length([nil, false, nil, 1, 1]) == 5
    end
  end

  describe "sum/1" do
    test "returns 0 for an empty list" do
      assert Lists.sum([]) == 0
    end

    test "sums positive integers" do
      assert Lists.sum([1, 2, 3, 4]) == 10
    end

    test "handles zero and negative integers" do
      assert Lists.sum([0, -1, 5, -4]) == 0
      assert Lists.sum([-5, -2, -3]) == -10
    end

    test "handles a single element" do
      assert Lists.sum([42]) == 42
    end
  end

  describe "reverse/1" do
    test "returns [] for an empty list" do
      assert Lists.reverse([]) == []
    end

    test "returns a single-element list unchanged" do
      assert Lists.reverse([:one]) == [:one]
    end

    test "reverses a list of several elements" do
      assert Lists.reverse([1, 2, 3, 4]) == [4, 3, 2, 1]
    end

    test "handles duplicates and nested terms" do
      assert Lists.reverse([1, 1, [2], %{a: 3}]) == [%{a: 3}, [2], 1, 1]
    end

    test "leaves the original list unchanged" do
      original = [1, 2, 3]

      assert Lists.reverse(original) == [3, 2, 1]
      assert original == [1, 2, 3]
    end
  end

  describe "flatten/1" do
    test "returns [] for an empty list" do
      assert Lists.flatten([]) == []
    end

    test "returns a flat list unchanged" do
      assert Lists.flatten([1, 2, 3]) == [1, 2, 3]
    end

    test "flattens one level of nesting" do
      assert Lists.flatten([1, [2, 3], 4]) == [1, 2, 3, 4]
    end

    test "flattens deeply nested lists in order" do
      assert Lists.flatten([1, [2, [3, [4]]], 5, []]) == [1, 2, 3, 4, 5]
    end

    test "removes empty nested lists" do
      assert Lists.flatten([[], [[]], [1, []]]) == [1]
    end

    test "keeps non-list terms intact" do
      assert Lists.flatten([{:a, 1}, [%{b: 2}], "three"]) == [{:a, 1}, %{b: 2}, "three"]
    end

    test "leaves the original nested list unchanged" do
      original = [1, [2, [3]]]

      assert Lists.flatten(original) == [1, 2, 3]
      assert original == [1, [2, [3]]]
    end
  end
end
