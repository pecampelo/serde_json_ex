defmodule StressBench do
  @keys ["password", "token"]
  @csv_path Path.join(__DIR__, "serde_json_ex.csv")

  def run do
    opts = options()
    IO.puts("Generating #{opts.files} documents with #{opts.records} records each...")
    documents = generate_documents(opts)
    IO.puts("Each document has about #{opts.payload_kb} KiB of payload data.")

    rows =
      for document <- documents,
          sample <- 1..opts.iterations do
        :erlang.garbage_collect()
        before_memory = :erlang.memory(:total)
        {micros, json} = :timer.tc(fn -> SerdeJsonEx.encode!(document.data, redact_keys: @keys) end)
        after_memory = :erlang.memory(:total)

        %{library: "SerdeJsonEx native redaction", document: document.id, sample: sample,
          input_term_bytes: document.bytes, output_bytes: byte_size(json),
          time_us: micros, memory_delta_bytes: after_memory - before_memory}
      end

    write_csv(rows)
    IO.puts("Wrote #{length(rows)} SerdeJsonEx measurements to #{@csv_path}")
  end

  defp options do
    args = System.argv()
    %{
      files: integer_arg(args, "--files", 20),
      records: integer_arg(args, "--records", 1_000),
      payload_kb: integer_arg(args, "--payload-kb", 1),
      iterations: integer_arg(args, "--iterations", 3)
    }
  end

  defp integer_arg(args, key, default) do
    case Enum.find_index(args, &(&1 == key)) do
      nil -> default
      index -> String.to_integer(Enum.at(args, index + 1))
    end
  end

  defp generate_documents(opts) do
    payload = String.duplicate("x", opts.payload_kb * 1_024)

    for file_id <- 1..opts.files do
      records =
        for record_id <- 1..opts.records do
          %{
            "id" => record_id,
            "password" => "secret-#{record_id}",
            "token" => "token-#{record_id}",
            "profile" => %{"display_name" => "User #{record_id}", "bio" => payload},
            "events" => [%{"kind" => "view", "payload" => payload}]
          }
        end

      data = %{"file_id" => file_id, "records" => records}
      %{id: file_id, data: data, bytes: byte_size(:erlang.term_to_binary(data))}
    end
  end

  defp write_csv(rows) do
    header = "library,document,sample,input_term_bytes,output_bytes,time_us,memory_delta_bytes\n"
    body = Enum.map_join(rows, "", fn row ->
      "#{row.library},#{row.document},#{row.sample},#{row.input_term_bytes},#{row.output_bytes},#{row.time_us},#{row.memory_delta_bytes}\n"
    end)
    File.write!(@csv_path, header <> body)
  end

end

StressBench.run()
