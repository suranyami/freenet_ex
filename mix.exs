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
      deps: deps(),
      description: description(),
      package: package(),
      name: "FreenetEx",
      source_url: @source_url,
      docs: docs()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :crypto, :ssl, :inets]
    ]
  end

  defp deps do
    [
      {:gun, "~> 2.1"},
      {:flatbuf, "~> 0.1.0", only: [:dev, :test], runtime: false},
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

  defp docs do
    [
      main: "readme",
      source_ref: "v#{@version}",
      source_url: @source_url,
      extras: [
        "README.md",
        "CHANGELOG.md",
        "ATTRIBUTION.md",
        "docs/DESIGN.md",
        "docs/DEV_NODE.md"
      ]
    ]
  end
end
