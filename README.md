# serde_json_ex

`serde_json_ex` explores ways to parse JSON, apply redaction and other transformations for JSON encoders without relying on regular-expression parsing. Its main reference is [Jsonrs](https://github.com/benhaney/jsonrs), a JSON library for Elixir powered by Rust and Serde. The current implementation is based on Jsonrs and exposes its `Jsonrs` Elixir API, with the OTP application named `:serde_json_ex`.

## Current capabilities

The implementation includes JSON encoding and decoding, pretty printing, a lean encoding mode, custom encoder support, and optional recursive key redaction.

For the upstream project’s usage, API, and history, see the [Jsonrs repository](https://github.com/benhaney/jsonrs).
