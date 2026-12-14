defmodule ElixirTrainer.Hooks.CheckMainSolutions do
  @stub_module ElixirTrainer.ExerciseStub
  @exercise_stub_file "exercises/exercise_stub.ex"

  def main(args) do
    case args do
      ["index"] ->
        files =
          git_output(["ls-files", "-z", "--cached", "--", "exercises"])
          |> exercise_files()

        check(files, fn file -> git_output(["show", ":" <> file]) end, "commit to main")

      ["ref", ref] ->
        files =
          git_output(["ls-tree", "-r", "-z", "--name-only", ref, "--", "exercises"])
          |> exercise_files()

        check(files, fn file -> git_output(["show", ref <> ":" <> file]) end, "push to main")

      _ ->
        fail("usage: check_main_solutions.exs index | ref <commit>")
    end
  end

  defp exercise_files(output) do
    output
    |> String.split(<<0>>, trim: true)
    |> Enum.filter(fn path ->
      String.ends_with?(path, ".ex") and path != @exercise_stub_file
    end)
  end

  defp check(files, read_file, action) do
    violations =
      Enum.flat_map(files, fn file ->
        content = read_file.(file)

        case Code.string_to_quoted(content, file: file) do
          {:ok, ast} ->
            ast
            |> definitions()
            |> Enum.reject(fn definition -> stub?(definition.body) end)
            |> Enum.map(fn definition ->
              "#{file}:#{definition.line}: #{definition.name}/#{definition.arity} contains an implementation"
            end)

          {:error, error} ->
            line =
              case error do
                {meta, _, _} when is_list(meta) -> Keyword.get(meta, :line, 1)
                _ -> 1
              end

            ["#{file}:#{line}: cannot parse exercise file: #{inspect(error)}"]
        end
      end)

    case violations do
      [] ->
        :ok

      _ ->
        IO.puts(
          :stderr,
          "Refusing to #{action}: main may only contain exercise stubs, not solutions."
        )

        Enum.each(violations, fn violation ->
          IO.puts(:stderr, "  " <> violation)
        end)

        IO.puts(:stderr, "Move solution work to a solution/<participant> branch.")
        System.halt(1)
    end
  end

  defp definitions(ast) do
    {_ast, definitions} =
      Macro.prewalk(ast, [], fn
        {kind, meta, [head, body]} = node, acc
        when kind in [:def, :defp, :defmacro, :defmacrop] and is_list(body) ->
          {name, arity} = name_and_arity(head)

          definition = %{
            name: name,
            arity: arity,
            body: Keyword.get(body, :do),
            line: Keyword.get(meta, :line, 0)
          }

          {node, [definition | acc]}

        node, acc ->
          {node, acc}
      end)

    Enum.reverse(definitions)
  end

  defp name_and_arity({:when, _meta, [head | _guards]}) do
    name_and_arity(head)
  end

  defp name_and_arity({name, _meta, args}) when is_atom(name) and is_list(args) do
    {name, length(args)}
  end

  defp name_and_arity({name, _meta, nil}) when is_atom(name) do
    {name, 0}
  end

  defp name_and_arity(_other), do: {:unknown, 0}

  defp stub?(nil), do: false
  defp stub?({:__block__, _meta, [expression]}), do: stub?(expression)
  defp stub?({:__block__, _meta, _expressions}), do: false

  defp stub?({{:., _meta, [module_ast, :not_implemented]}, _call_meta, args})
       when is_list(args) do
    length(args) == 3 and module_name(module_ast) == @stub_module
  end

  defp stub?(_other), do: false

  defp module_name({:__aliases__, _meta, parts}) when is_list(parts) do
    Module.concat(parts)
  end

  defp module_name(atom) when is_atom(atom), do: atom
  defp module_name(_other), do: nil

  defp git_output(args) do
    case System.cmd("git", args, stderr_to_stdout: false) do
      {output, 0} ->
        output

      {output, status} ->
        fail("git #{Enum.join(args, " ")} failed (#{status}): #{String.trim(output)}")
    end
  end

  defp fail(message) do
    IO.puts(:stderr, message)
    System.halt(1)
  end
end

ElixirTrainer.Hooks.CheckMainSolutions.main(System.argv())
