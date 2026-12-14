defmodule ElixirTrainer.ExerciseStub do
  @moduledoc false

  @spec not_implemented(module(), atom(), non_neg_integer()) :: term()
  def not_implemented(module, function, arity) do
    raise "not implemented: #{inspect(module)}.#{function}/#{arity}"
  end
end
