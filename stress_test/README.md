# JSON encoder stress test

This folder compares Jsonrs by Ben Haney as the baseline with SerdeJsonEx encoding the same generated documents and redacting `password` and `token` keys. Redaction is enabled only for SerdeJsonEx. The runners are isolated because these versions of the libraries require incompatible Rustler precompiled dependencies.

The generator creates many large in-memory JSON-shaped documents. Each has the requested number of records and repeated payload data. Each runner records input term size, output JSON size, elapsed encoding time, and approximate BEAM memory delta for every document and iteration.

## Run the benchmark

Requirements: Elixir/Mix, Rust (`rustc` and `cargo`) for the SerdeJsonEx NIF, and network access on the first Jsonrs run.

From the repository root, fetch this project's dependencies and run the SerdeJsonEx benchmark:

```powershell
mix deps.get
$env:FORCE_SERDE_JSON_EX_BUILD = "true"
mix run stress_test/bench.exs -- --files 20 --records 1000 --payload-kb 1 --iterations 3
```

Run Jsonrs separately with the same settings:

```powershell
elixir stress_test/jsonrs_bench.exs -- --files 20 --records 1000 --payload-kb 1 --iterations 3
```

Then combine both CSV files and generate the report:

```powershell
elixir stress_test/report.exs
```

The runners write `serde_json_ex.csv` and `jsonrs.csv`; the report step creates `report.html`. Open it in a browser to see an interactive chart with encoding time, output size, and memory delta, plus a table containing every measurement. The chart loads Plotly from a CDN, so the browser needs network access to display it.

Increase settings gradually. The runners retain all generated documents in memory, so large record counts and payloads can use substantial RAM. Memory delta is approximate and noisy; use elapsed time and output size as the more reliable measurements.
