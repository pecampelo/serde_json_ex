alias Path, as: P

dir = __DIR__
rows =
  ["jsonrs.csv", "serde_json_ex.csv"]
  |> Enum.flat_map(fn name ->
    path = P.join(dir, name)
    unless File.exists?(path), do: raise("Missing #{path}; run both benchmark scripts first")
    [_header | lines] = File.read!(path) |> String.split("\n", trim: true)
    Enum.map(lines, fn line ->
      [library, document, sample, input, output, time, memory] = String.split(line, ",")
      [library, String.to_integer(document), String.to_integer(sample), String.to_integer(input),
       String.to_integer(output), String.to_integer(time), String.to_integer(memory)]
    end)
  end)

encoded_rows = Enum.map_join(rows, ",", fn row ->
  "[\"#{Enum.at(row, 0)}\",#{Enum.drop(row, 1) |> Enum.join(",")}]"
end)

html = """
<!doctype html><html><head><meta charset="utf-8"><title>JSON encoder stress test</title>
<script src="https://cdn.plot.ly/plotly-2.35.2.min.js"></script>
<style>body{font:15px system-ui;margin:24px;color:#222}#chart{height:650px}table{border-collapse:collapse;width:100%;font:13px monospace}th,td{border:1px solid #ddd;padding:6px;text-align:right}th:first-child,td:first-child{text-align:left}h1{margin-bottom:4px}.note{color:#555}</style></head><body>
<h1>JSON encoder stress test</h1><p class="note">Jsonrs baseline versus SerdeJsonEx with native key redaction. Redaction is enabled only for SerdeJsonEx. Lower encoding time is better. All benchmark samples appear in the chart and table.</p>
<div id="chart"></div><h2>All measurements</h2><div id="table"></div>
<script>const raw=[#{encoded_rows}];const fields=['library','document','sample','input_term_bytes','output_bytes','time_us','memory_delta_bytes'];const rows=raw.map(a=>Object.fromEntries(fields.map((f,i)=>[f,a[i]])));const libs=[...new Set(rows.map(r=>r.library))];const metricNames=[['time_us','Encoding time (µs)'],['output_bytes','Output bytes'],['memory_delta_bytes','BEAM memory delta (bytes)']];const traces=[];metricNames.forEach(([metric,label],m)=>{for(const lib of libs){const d=rows.filter(r=>r.library===lib);traces.push({x:d.map(r=>'doc '+r.document+' / run '+r.sample),y:d.map(r=>r[metric]),name:lib+' — '+label,type:'bar',xaxis:m===0?'x':'x'+(m+1),yaxis:m===0?'y':'y'+(m+1),visible:m===0?true:'legendonly'});}});Plotly.newPlot('chart',traces,{barmode:'group',grid:{rows:3,columns:1,pattern:'independent'},title:'All samples by document and iteration',height:700});document.getElementById('table').innerHTML='<table><thead><tr>'+fields.map(k=>'<th>'+k+'</th>').join('')+'</tr></thead><tbody>'+rows.map(r=>'<tr>'+fields.map(k=>'<td>'+r[k]+'</td>').join('')+'</tr>').join('')+'</tbody></table>';</script></body></html>
"""

File.write!(P.join(dir, "report.html"), html)
IO.puts("Wrote #{length(rows)} data points to #{P.join(dir, "report.html")}")
