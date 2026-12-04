use rustler::{Env, NifResult, Term};
use serde_rustler::{from_term, to_term};
use serde::{Deserialize, Serialize};
use std::collections::HashSet;
fn redact_json(value: &mut serde_json::Value, keys: &HashSet<String>) {
  match value {
    serde_json::Value::Object(map) => {
      for (key, nested) in map.iter_mut() {
        if keys.contains(key) {
          *nested = serde_json::Value::String("[REDACTED]".to_owned());
        } else {
          redact_json(nested, keys);
        }
      }
    }
    serde_json::Value::Array(values) => {
      for nested in values { redact_json(nested, keys); }
    }
    _ => {}
  }
}

rustler::rustler_export_nifs! {
  "Elixir.SerdeJsonEx",
  [
    ("nif_encode!", 1, encode, rustler::schedule::SchedulerFlags::DirtyCpu),
    ("nif_decode!", 1, decode, rustler::schedule::SchedulerFlags::DirtyCpu),
    ("nif_encode_pretty!", 2, encode_pretty, rustler::schedule::SchedulerFlags::DirtyCpu),
    ("nif_encode_redacted!", 3, encode_redacted, rustler::schedule::SchedulerFlags::DirtyCpu),
  ],
  None
}

fn encode_redacted<'a>(env: Env<'a>, args: &[Term<'a>]) -> NifResult<Term<'a>> {
  let keys: Vec<String> = from_term(args[1])?;
  let keys: HashSet<String> = keys.into_iter().collect();
  let mut value = serde_json::Value::deserialize(serde_rustler::Deserializer::from(args[0]))
    .map_err(|_| rustler::Error::RaiseAtom("encode_error"))?;
  redact_json(&mut value, &keys);
  let indent_size: i64 = from_term(args[2])?;
  let buf = if indent_size < 0 {
    serde_json::to_vec(&value).map_err(|_| rustler::Error::RaiseAtom("encode_error"))?
  } else {
    let indent = std::iter::repeat(" ").take(indent_size as usize).collect::<String>();
    let formatter = serde_json::ser::PrettyFormatter::with_indent(indent.as_bytes());
    let mut buf = Vec::new();
    value.serialize(&mut serde_json::Serializer::with_formatter(&mut buf, formatter))
      .map_err(|_| rustler::Error::RaiseAtom("encode_error"))?;
    buf
  };
  to_term(env, serde_bytes::Bytes::new(&buf)).map_err(|e| e.into())
}

fn encode<'a>(env: Env<'a>, args: &[Term<'a>]) -> NifResult<Term<'a>> {
  // Buffer for serde_json's serializer to write to
  let mut buf = Vec::new();
  serde_transcode::transcode(
    serde_rustler::Deserializer::from(args[0]),
    &mut serde_json::Serializer::new(&mut buf)
  ).or(Err(rustler::Error::RaiseAtom("encode_error")))?;
  // Turn the json buffer back into an Elixir binary (string) term
  to_term(env, serde_bytes::Bytes::new(&buf)).map_err(|e| e.into())
}

// Takes a term and an indentation size
fn encode_pretty<'a>(env: Env<'a>, args: &[Term<'a>]) -> NifResult<Term<'a>> {
  // Buffer for serde_json's serializer to write to
  let mut buf = Vec::new();
  let indent_size: u32 = from_term(args[1])?;
  let indent = std::iter::repeat(" ").take(indent_size as usize).collect::<String>();
  let formatter = serde_json::ser::PrettyFormatter::with_indent(indent.as_bytes());
  serde_transcode::transcode(
    serde_rustler::Deserializer::from(args[0]),
    &mut serde_json::Serializer::with_formatter(&mut buf, formatter)
  ).or(Err(rustler::Error::RaiseAtom("encode_error")))?;
  // Turn the json buffer back into an Elixir binary (string) term
  to_term(env, serde_bytes::Bytes::new(&buf)).map_err(|e| e.into())
}

fn decode<'a>(env: Env<'a>, args: &[Term<'a>]) -> NifResult<Term<'a>> {
  // Transcode the Json bytes from an Elixir string term right back into a deserialized Elixir term
  serde_transcode::transcode(
    &mut serde_json::Deserializer::from_slice(from_term(args[0])?),
    serde_rustler::Serializer::from(env)
  ).map_err(|e| e.into())
}
