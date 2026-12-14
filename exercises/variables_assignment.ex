defmodule ElixirTrainer.Exercises.VariablesAssignment do
  @moduledoc """
  Practice variable binding, rebinding, pattern matching, and immutability.

  ## Tasks

  1. `swap/1` — return a two-element tuple with its elements in reverse order.
  2. `double_with_original/1` — bind the input to `original`, rebind the input
     variable to twice its value, and return `{original, doubled}`.
  3. `first_matches?/2` — return `true` when the first element of a list matches
     `expected` using pattern matching, otherwise `false`. An empty list returns
     `false`.

  ## Constraints

  - Do not mutate values; rebinding creates a new binding to a new value.
  - Use pattern matching in function heads where it makes the data shape clear.
  - For `first_matches?/2`, use the pin operator so `expected` is matched rather
    than rebound. Pattern matching is strict: `1` does not match `1.0`.

  ## Edge cases

  - Swapping equal values, `nil`, `false`, and nested terms.
  - Zero, negative, and large integers for `double_with_original/1`.
  - Empty lists, `nil` and `false` as expected values, and a first element that
    differs even when a later element matches.
  """

  @doc """
  Swaps the two elements of a tuple.

  ## Examples

      iex> swap({1, 2})
      {2, 1}
  """
  @spec swap({term(), term()}) :: {term(), term()}
  def swap({a, b}) do
    {b, a}
  end

  @doc """
  Returns `{original, doubled}` for the given integer.

  Bind the argument to a variable, rebind that variable to twice its value,
  and return both the original and rebound values.
  """
  @spec double_with_original(integer()) :: {integer(), integer()}
  def double_with_original(value) when is_integer(value) do
    original = value
    value = value * 2
    {original, value}
  end

  @doc """
  Returns `true` if the first element of `list` strictly matches `expected`.

  Retrieve the first element by pattern matching on the list, and use the pin
  operator so `expected` is matched rather than rebound. Returns `false` for an
  empty list or when the first element does not match `expected`.
  """
  @spec first_matches?(term(), [term()]) :: boolean()
  def first_matches?(_, []), do: false

  def first_matches?(expected, [head | _]) do
    case head do
      ^expected -> true
      _ -> false
    end
  end
end
