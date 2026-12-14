defmodule ElixirTrainer.Exercises.MapsTest do
  use ExUnit.Case, async: true

  alias ElixirTrainer.Exercises.Maps

  describe "get_or_default/3" do
    test "returns the value for an existing key" do
      assert Maps.get_or_default(%{name: "Ada"}, :name, "unknown") == "Ada"
    end

    test "returns the default when the key is absent" do
      assert Maps.get_or_default(%{name: "Ada"}, :age, 0) == 0
    end

    test "does not replace nil or false values with the default" do
      map = %{nickname: nil, active: false}

      assert Maps.get_or_default(map, :nickname, "none") == nil
      assert Maps.get_or_default(map, :active, true) == false
    end

    test "treats atom and string keys as distinct" do
      map = %{:count => 1, "count" => 2}

      assert Maps.get_or_default(map, :count, 0) == 1
      assert Maps.get_or_default(map, "count", 0) == 2
      assert Maps.get_or_default(map, :missing, :fallback) == :fallback
    end

    test "handles empty maps" do
      assert Maps.get_or_default(%{}, :key, :default) == :default
    end
  end

  describe "put_if_absent/3" do
    test "adds a key to an empty map" do
      assert Maps.put_if_absent(%{}, :count, 1) == %{count: 1}
    end

    test "adds a key when it is absent" do
      assert Maps.put_if_absent(%{a: 1}, :b, 2) == %{a: 1, b: 2}
    end

    test "keeps the existing value when the key is present" do
      assert Maps.put_if_absent(%{a: 1}, :a, 99) == %{a: 1}
    end

    test "treats nil and false as present values" do
      map = %{a: nil, b: false}

      assert Maps.put_if_absent(map, :a, 1) == %{a: nil, b: false}
      assert Maps.put_if_absent(map, :b, true) == %{a: nil, b: false}
    end

    test "leaves the original map unchanged" do
      original = %{a: 1}

      result = Maps.put_if_absent(original, :b, 2)

      assert result == %{a: 1, b: 2}
      assert original == %{a: 1}
    end
  end

  describe "increment/2" do
    test "sets an absent key to 1" do
      assert Maps.increment(%{}, :count) == %{count: 1}
    end

    test "increments an existing integer" do
      assert Maps.increment(%{count: 4}, :count) == %{count: 5}
    end

    test "handles zero and negative counts" do
      assert Maps.increment(%{count: 0}, :count) == %{count: 1}
      assert Maps.increment(%{count: -2}, :count) == %{count: -1}
    end

    test "works with atom and string keys" do
      map = %{:count => 1, "count" => 10}

      assert Maps.increment(map, :count) == %{:count => 2, "count" => 10}
      assert Maps.increment(map, "count") == %{:count => 1, "count" => 11}
    end

    test "leaves other keys and the original map unchanged" do
      original = %{a: 1, b: 2}

      assert Maps.increment(original, :a) == %{a: 2, b: 2}
      assert original == %{a: 1, b: 2}
    end
  end

  describe "merge_counts/2" do
    test "returns an empty map when both maps are empty" do
      assert Maps.merge_counts(%{}, %{}) == %{}
    end

    test "keeps counts from disjoint maps" do
      assert Maps.merge_counts(%{a: 1}, %{b: 2}) == %{a: 1, b: 2}
    end

    test "adds counts for keys present in both maps" do
      assert Maps.merge_counts(%{a: 1, b: 2}, %{b: 3, c: 4}) == %{a: 1, b: 5, c: 4}
    end

    test "handles zero and negative counts" do
      assert Maps.merge_counts(%{a: 0, b: -1}, %{a: 0, b: -2, c: 0}) == %{
               a: 0,
               b: -3,
               c: 0
             }
    end

    test "handles empty maps on either side" do
      counts = %{a: 1, b: 2}

      assert Maps.merge_counts(%{}, counts) == counts
      assert Maps.merge_counts(counts, %{}) == counts
    end

    test "keeps atom and string keys distinct" do
      assert Maps.merge_counts(%{:a => 1, "a" => 2}, %{"a" => 3}) == %{:a => 1, "a" => 5}
    end

    test "leaves both input maps unchanged" do
      left = %{a: 1, b: 2}
      right = %{b: 3, c: 4}

      assert Maps.merge_counts(left, right) == %{a: 1, b: 5, c: 4}
      assert left == %{a: 1, b: 2}
      assert right == %{b: 3, c: 4}
    end
  end
end
