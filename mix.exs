defmodule SerdeJsonEx.MixProject do
  use Mix.Project

  @version "0.2.1"

  def project do
    [
      app: :serde_json_ex,
      version: @version,
      elixir: "~> 1.9",
      start_permanent: Mix.env() == :prod,
      rustler_crates: rustler_crates(),
      deps: deps(),
      description: description(),
      package: package(),
      docs: docs(),
      source_url: "https://github.com/benhaney/serde_json_ex"
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:rustler_precompiled, "~> 0.6.1"},
      {:rustler, "~> 0.27.0", optional: true},
      {:ex_doc, "~> 0.27", only: :dev, runtime: false}
    ]
  end

  defp rustler_crates do
    [
      serde_json_ex: [path: "native/serde_json_ex", mode: if(Mix.env() == :prod, do: :release, else: :debug)]
    ]
  end

  defp description() do
    """
    A fully-featured and performant JSON library powered by Rust
    """
  end

  defp package() do
    [
      maintainers: ["Pedro Campelo"],
      licenses: ["Unlicense"],
      links: %{"GitHub" => "https://github.com/pecampelo/serde_json_ex"},
      files: [
        "lib",
        "mix.exs",
        "README*",
        "native/serde_json_ex/src",
        "native/serde_json_ex/.cargo",
        "native/serde_json_ex/README*",
        "native/serde_json_ex/Cargo*",
        "checksum-*.exs"
      ]
    ]
  end

  defp docs() do
    [
      main: "readme",
      name: "SerdeJsonEx",
      source_ref: "v#{@version}",
      canonical: "http://hexdocs.pm/serde_json_ex",
      source_url: "https://github.com/pecampelo/serde_json_ex",
      extras: [
        "README.md"
      ]
    ]
  end
end
