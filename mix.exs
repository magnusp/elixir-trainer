defmodule ElixirTrainer.MixProject do
  use Mix.Project

  def project do
    [
      app: :elixir_trainer,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      aliases: aliases(),
      deps: deps()
    ]
  end

  def cli do
    [preferred_envs: ["test.watch": :test]]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp elixirc_paths(_env), do: ["lib", "exercises"]

  defp aliases do
    [
      compile: "compile --warnings-as-errors",
      test: "test --warnings-as-errors"
    ]
  end

  defp deps do
    [
      {:mix_test_watch, "~> 1.4", only: [:dev, :test], runtime: false}
    ]
  end
end
