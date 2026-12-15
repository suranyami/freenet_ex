defmodule FreenetEx.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/suranyami/freenet_ex"

  def project do
    [
      app: :freenet_ex,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      description: description(),
      package: package(),
      name: "FreenetEx",
      source_url: @source_url,
      docs: docs(),
      usage_rules: usage_rules()
    ]
  end

  def cli do
    [preferred_envs: [precommit: :test, "precommit.fast": :test]]
  end

  def application do
    [
      extra_applications: [:logger, :crypto, :ssl, :inets]
    ]
  end

  defp deps do
    [
      {:gun, "~> 2.1"},
      # Schema compiled into modules at compile time: no generated files to
      # commit, lint or drift-check. Chosen over :flatbuf for the flatc interop
      # tests and correct include/namespace handling. See docs/DESIGN.md.
      {:flatbuffer, "~> 0.6.1"},
      # Tooling. dev/test only, never in the release path.
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:styler, "~> 1.12", only: [:dev, :test], runtime: false},
      {:usage_rules, "~> 1.3", only: :dev},
      {:igniter, "~> 0.6", only: :dev},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  defp description do
    "Elixir client for the Freenet node API — contracts, delegates and live " <>
      "subscriptions over the local node's WebSocket interface."
  end

  defp package do
    [
      licenses: ["LGPL-3.0-or-later"],
      # The FlatBuffers schemas in priv/fbs are vendored verbatim from
      # freenet-stdlib (LGPL-3.0), which is why this package carries the same
      # licence. See ATTRIBUTION.md.
      files: ~w(lib priv docs mix.exs README.md CHANGELOG.md LICENSE.md ATTRIBUTION.md),
      links: %{
        "GitHub" => @source_url,
        "Freenet" => "https://freenet.org",
        "Manual" => "https://freenet.org/build/manual/"
      }
    ]
  end

  # Two gates, wired to the tracked hooks in .githooks/ (see scripts/setup-githooks.sh).
  # `precommit.fast` is the pre-commit hook: seconds, so committing stays cheap.
  # `precommit` is the pre-push hook.
  #
  # dialyzer is deliberately absent: it is not wired in here, and a gate that is
  # red on arrival gets disabled instead of satisfied. See docs/DESIGN.md.
  defp aliases do
    [
      "precommit.fast": [
        "compile --warnings-as-errors",
        "format --check-formatted",
        "credo -a --strict"
      ],
      precommit: ["precommit.fast", "test"]
    ]
  end

  # AGENTS.md is generated: the config below is the source of truth and
  # `mix usage_rules.sync` rewrites the managed sections. Hand-written content
  # above the managed markers is preserved.
  defp usage_rules do
    [
      file: "AGENTS.md",
      usage_rules: [:elixir, :otp]
    ]
  end

  defp docs do
    [
      main: "readme",
      source_ref: "v#{@version}",
      source_url: @source_url,
      extras: [
        "README.md",
        "CHANGELOG.md",
        "ATTRIBUTION.md",
        "docs/ARCHITECTURE.md",
        "docs/DESIGN.md",
        "docs/DEV_NODE.md",
        "docs/CI.md",
        "docs/FACTORY.md"
      ]
    ]
  end
end
