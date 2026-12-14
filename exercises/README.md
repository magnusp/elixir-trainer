# Elixir Trainer Exercises

Start with these three foundation exercises:

| Exercise | File | Test command |
| --- | --- | --- |
| Variables, assignment, and pattern matching | `exercises/variables_assignment.ex` | `mix test test/exercises/variables_assignment_test.exs` |
| Lists and recursion | `exercises/lists.ex` | `mix test test/exercises/lists_test.exs` |
| Maps and immutability | `exercises/maps.ex` | `mix test test/exercises/maps_test.exs` |

The modules are stubs that raise `"not implemented: Module.function/arity"`,
so every test fails until the corresponding function has a working implementation.

## First-time setup

Create a personal solution branch from `main` and enable the repository hooks:

```sh
git switch main
git pull --ff-only
git switch -c solution/<your-name>
git config core.hooksPath .githooks
```

The hooks refuse commits and pushes to `main` that add solution implementations;
new exercises belong on `main`, while solutions stay on your personal branch.

## Workflow

1. Read the `@moduledoc`, `@doc`, and `@spec` in the exercise file.
2. Implement one function at a time in the exercise module.
3. Run only that exercise's test file while iterating.
4. Run the full suite and formatter before asking for a review:

   ```sh
   mix test
   mix format --check-formatted
   ```

5. To rerun affected tests automatically on save:

   ```sh
   mix test.watch --stale
   ```
