defmodule ElixirTrainer.Exercises.Lists do
  @moduledoc """
  Practice recursive list processing with `[head | tail]` pattern matching.

  Lists in Elixir are singly linked lists. Prefer recursion and pattern matching
  over `Enum` helper functions for these tasks.

  ## Tasks

  1. `my_length/1` — return the number of top-level elements in a list.
  2. `sum/1` — return the sum of a list of integers; return `0` for `[]`.
  3. `reverse/1` — return a new list with the elements in reverse order.
  4. `flatten/1` — recursively flatten nested lists into a single flat list.

  ## Constraints

  - Do not use `Enum` or `List` helper functions for the core logic.
  - Treat nested lists as single elements for `my_length/1`.
  - `flatten/1` must preserve the left-to-right order of elements.

  ## Edge cases

  - Empty lists and lists containing one element.
  - Negative numbers and zero for `sum/1`.
  - Duplicate values, nested lists, and non-list terms inside lists.
  - Empty nested lists such as `[[]]` and `[[], [1]]`.
  - Inputs must remain unchanged after each call.
  """

  @doc """
  Returns the number of top-level elements in `list`.

  ## Examples

      iex> my_length([])
      0

      iex> my_length([1, [2, 3], :four])
      3
  """
  @spec my_length([term()]) :: non_neg_integer()
  def my_length(_list) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :my_length, 1)
  end

  @doc """
  Returns the sum of all integers in `list`, or `0` for an empty list.
  """
  @spec sum([integer()]) :: integer()
  def sum(_list), do: ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :sum, 1)

  @doc """
  Returns a new list with the elements of `list` in reverse order.
  """
  @spec reverse([term()]) :: [term()]
  def reverse(_list) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :reverse, 1)
  end

  @doc """
  Recursively flattens nested lists into a single list, preserving order.

  Non-list terms are kept as-is, and empty nested lists contribute no elements.
  """
  @spec flatten([term()]) :: [term()]
  def flatten(_list) do
    ElixirTrainer.ExerciseStub.not_implemented(__MODULE__, :flatten, 1)
  end
end
