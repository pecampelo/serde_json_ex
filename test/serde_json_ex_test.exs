defmodule SerdeJsonExTest do
  use ExUnit.Case
  doctest SerdeJsonEx

  defmodule Container do
    defstruct [:payload]
  end

  describe "encodes" do
    test "simple map" do
      assert SerdeJsonEx.encode!(%{"foo" => 5}) == ~s({"foo":5})
      assert SerdeJsonEx.encode!({:ok, :error}) == ~s(["ok","error"])
    end

    test "struct using fallback protocol" do
      assert SerdeJsonEx.encode!(%Container{payload: ~T[12:00:00]}) == ~s({"payload":"12:00:00"})
    end

    test "nested types" do
      assert SerdeJsonEx.encode!(%{a: [3, {URI.parse("http://foo.bar"), ~T[12:00:00]}]}) ==
               ~s({"a":[3,["http://foo.bar","12:00:00"]]})
    end

    test "prettily" do
      assert SerdeJsonEx.encode!([1], pretty: 2) == "[\n  1\n]"
    end

    test "without custom protocols when lean" do
      assert "12:00:00" == SerdeJsonEx.encode!(~T[12:00:00]) |> SerdeJsonEx.decode!()

      assert %{"hour" => _, "minute" => _, "second" => _} =
               SerdeJsonEx.encode!(~T[12:00:00], lean: true) |> SerdeJsonEx.decode!()
    end

    test "redacts configured keys recursively" do
      previous = Application.get_env(:serde_json_ex, :redact_keys)
      Application.put_env(:serde_json_ex, :redact_keys, ["password", "token"])

      on_exit(fn ->
        if previous do
          Application.put_env(:serde_json_ex, :redact_keys, previous)
        else
          Application.delete_env(:serde_json_ex, :redact_keys)
        end
      end)

      assert SerdeJsonEx.encode!(%{password: "secret", nested: [%{"token" => "abc", ok: true}]}) ==
               ~s({"password":"[REDACTED]","nested":[{"token":"[REDACTED]","ok":true}]})
    end

    test "per-call redaction keys override configured keys" do
      previous = Application.get_env(:serde_json_ex, :redact_keys)
      Application.put_env(:serde_json_ex, :redact_keys, ["password"])

      on_exit(fn ->
        if previous do
          Application.put_env(:serde_json_ex, :redact_keys, previous)
        else
          Application.delete_env(:serde_json_ex, :redact_keys)
        end
      end)

      assert SerdeJsonEx.encode!(%{password: "secret", token: "abc"}, redact_keys: ["token"]) ==
               ~s({"password":"secret","token":"[REDACTED]"})
    end
  end

  describe "decodes" do
    test "simple map" do
      assert SerdeJsonEx.decode!(~s({"foo":5})) == %{"foo" => 5}
    end
  end
end
