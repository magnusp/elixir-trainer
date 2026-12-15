# Builds a shadow Elixir.File module that works inside Delta's Linux terminal
# sandbox. See AGENTS.md ("Delta sandboxed terminal") for the full story.
#
# Inside the sandbox every mount is read-only and allowed writes are replayed
# by Delta's supervisor. `futimens` on a read-only descriptor is not brokered,
# so File.touch/2 fails with :erofs. The patched touch/2 keeps the original
# path and falls back to GNU `touch -d @<epoch>` when that happens.
#
# If native File.touch/2 works, this script prints a notice and exits with
# status 10 so scripts/mix-sandbox runs plain mix without the shim.

root = Path.expand("..", __DIR__)
shim_dir = Path.join([root, "_build", "mix_sandbox"])
ebin_dir = Path.join(shim_dir, "ebin")
patched_path = Path.join(shim_dir, "file.ex")
digest_path = Path.join(shim_dir, "digest")

File.mkdir_p!(shim_dir)

native_touch? =
  Enum.all?(
    [
      Path.join(shim_dir, "touch_probe"),
      Path.join(
        System.tmp_dir!(),
        "mix_sandbox_touch_probe_#{System.unique_integer([:positive])}"
      )
    ],
    fn path ->
      result = File.touch(path)
      File.rm(path)
      result == :ok
    end
  )

if native_touch? do
  IO.puts(
    :stderr,
    "mix-sandbox: File.touch/2 works natively; the Delta sandbox shim is no longer needed."
  )

  IO.puts(:stderr, "mix-sandbox: Plain `mix ...` works here; running mix without the shim.")
  System.halt(10)
end

source_path = Path.join([to_string(:code.lib_dir(:elixir)), "lib", "file.ex"])

source =
  case File.read(source_path) do
    {:ok, source} ->
      source

    {:error, reason} ->
      IO.puts(:stderr, "mix-sandbox: cannot read #{source_path}: #{inspect(reason)}")
      System.halt(1)
  end

old_universal = ~S"""
  def touch(path, time) when is_tuple(time) do
    path = IO.chardata_to_string(path)

    with {:error, :enoent} <- :elixir_utils.change_universal_time(path, time),
         :ok <- write(path, "", [:raw, :append]),
         do: :elixir_utils.change_universal_time(path, time)
  end
"""

new_universal = ~S"""
  def touch(path, time) when is_tuple(time) do
    path = IO.chardata_to_string(path)
    posix_time = :calendar.datetime_to_gregorian_seconds(time) - 62_167_219_200

    case :elixir_utils.change_universal_time(path, time) do
      :ok ->
        :ok

      {:error, :enoent} ->
        with :ok <- write(path, "", [:raw, :append]) do
          shell_touch(path, posix_time)
        end

      {:error, :erofs} ->
        shell_touch(path, posix_time)

      error ->
        error
    end
  end
"""

old_posix = ~S"""
  def touch(path, time) when is_integer(time) do
    path = IO.chardata_to_string(path)

    with {:error, :enoent} <- :elixir_utils.change_posix_time(path, time),
         :ok <- write(path, "", [:raw, :append]),
         do: :elixir_utils.change_posix_time(path, time)
  end
"""

new_posix = ~S"""
  def touch(path, time) when is_integer(time) do
    path = IO.chardata_to_string(path)

    case :elixir_utils.change_posix_time(path, time) do
      :ok ->
        :ok

      {:error, :enoent} ->
        with :ok <- write(path, "", [:raw, :append]) do
          shell_touch(path, time)
        end

      {:error, :erofs} ->
        shell_touch(path, time)

      error ->
        error
    end
  end

  defp shell_touch(path, time) do
    case System.find_executable("touch") do
      nil ->
        {:error, :enoent}

      touch ->
        case System.cmd(touch, ["-d", "@#{time}", path], stderr_to_stdout: true) do
          {_, 0} -> :ok
          _ -> {:error, :erofs}
        end
    end
  end
"""

replace_once = fn text, old, new ->
  case length(String.split(text, old)) do
    2 ->
      String.replace(text, old, new, global: false)

    _ ->
      IO.puts(
        :stderr,
        "mix-sandbox: unsupported Elixir File.touch/2 source; update scripts/mix_sandbox_shim.exs"
      )

      System.halt(1)
  end
end

patched =
  source
  |> then(&replace_once.(&1, old_universal, new_universal))
  |> then(&replace_once.(&1, old_posix, new_posix))

digest = Base.encode16(:erlang.md5(patched), case: :lower)
beam_path = Path.join(ebin_dir, "Elixir.File.beam")

if File.read(digest_path) != {:ok, digest} or not File.exists?(beam_path) do
  File.mkdir_p!(ebin_dir)
  File.write!(patched_path, patched)

  elixirc =
    case System.find_executable("elixirc") do
      nil ->
        IO.puts(:stderr, "mix-sandbox: elixirc not found on PATH")
        System.halt(1)

      path ->
        path
    end

  {output, status} =
    System.cmd(elixirc, ["--ignore-module-conflict", "-o", ebin_dir, patched_path],
      stderr_to_stdout: true
    )

  if status != 0 do
    IO.puts(:stderr, "mix-sandbox: failed to compile File shim:\n#{output}")
    System.halt(status)
  end

  File.write!(digest_path, digest)
end
