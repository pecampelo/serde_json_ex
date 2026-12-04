# NIF for Elixir.SerdeJsonEx

Implements `encode` and `decode` and exposes them as `Elixir.SerdeJsonEx.encode!` and `Elixir.SerdeJsonEx.decode!` respectively for use in an Elixir module.

Uses `serde_rustler` and `serde_json` (de)serializers to implement transcoding
