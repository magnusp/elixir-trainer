defmodule ElixirTrainer.Exercises.Maps do
  @moduledoc """
  Practice working with immutable maps.

  ## Tasks

  1. `get_or_default/3` — return the value for `key`, or `default` when the key
     is absent. Existing keys with `nil` or `false` values must return those
     values, not the default.
  2. `put_if_absent/3` — add `key => value` only when `key` is not already
     present. An existing key keeps its value, even if that value is `nil` or
     `false`.
  3. `increment/2` — increment the integer stored under `key` by one. If the
     key is absent, store `1`.
  4. `merge_counts/2` — combine two maps of integer counts by adding values for
     keys present in both. Keys present in only one map keep their count.

  ## Constraints

  - Do not mutate the input maps; return new maps.
  - Assume `increment/2` receives maps whose existing values are integers.
  - Assume `merge_counts/2` receives maps whose values are integers.

  ## Edge cases

  - Empty maps.
  - Keys whose values are `nil` or `false`.
  - Atom keys and string keys are distinct keys.
  - Zero and negative counts.
  - Input maps must remain unchanged after each call.
  """

  @doc """
  Returns the value stored under `key`, or `default` when `key` is absent.

  A stored value of `nil` or `false` is still present and must be returned.
  """
  @spec get_or_default(map(), term(), term()) :: term()
  def get_or_default(_map, _key, _default) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :get_or_default, 3)
  end

  @doc """
  Returns `map` with `key => value` added only if `key` is absent.
  """
  @spec put_if_absent(map(), term(), term()) :: map()
  def put_if_absent(_map, _key, _value) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :put_if_absent, 3)
  end

  @doc """
  Increments the integer under `key` by one, or stores `1` if `key` is absent.
  """
  @spec increment(map(), term()) :: map()
  def increment(_map, _key) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :increment, 2)
  end

  @doc """
  Combines two count maps by summing values for keys present in both.

  Keys present in only one map retain their count.
  """
  @spec merge_counts(map(), map()) :: map()
  def merge_counts(_left, _right) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :merge_counts, 2)
  end
end
