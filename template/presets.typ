// SPDX-License-Identifier: GPL-3.0-or-later
// Read data safely without evaluating strings from JSON.
#let schema = json("/presets/schema.json")

#let merge(base, extra) = {
  let result = base
  for (key, value) in extra {
    result.insert(key, if type(value) == dictionary and type(result.at(key, default: none)) == dictionary {
      merge(result.at(key), value)
    } else { value })
  }
  result
}

#let length-value(value, where) = {
  let found = value.match(regex("^([0-9]+(?:\\.[0-9]+)?|\\.[0-9]+)(pt|mm|cm|in|em)$"))
  assert(found != none, message: where + " requires an explicit unit, e.g. 20pt, 2.8cm, or 2em")
  let n = float(found.captures.at(0))
  let unit = found.captures.at(1)
  n * if unit == "pt" { 1pt } else if unit == "mm" { 1mm } else if unit == "cm" { 1cm } else if unit == "in" { 1in } else { 1em }
}

// Validate supported types, required fields, enums, and units against the shared schema, then convert to Typst values.
#let decode(value, rule, where, native: false) = {
  if "$ref" in rule { return decode(value, schema.at("$defs").at(rule.at("$ref").split("/").last()), where, native: native) }
  let special = rule.at("x-typst", default: none)
  if native and special == "length" and type(value) == type(1pt) { return value }
  if native and special == "alignment" and type(value) == type(center) { return value }
  let kind = rule.at("type", default: none)
  let valid = if kind == "object" { type(value) == dictionary }
    else if kind == "array" { type(value) == array }
    else if kind == "string" { type(value) == str }
    else if kind == "boolean" { type(value) == bool }
    else if kind == "integer" { type(value) == int }
    else { false }
  assert(valid, message: where + " has an invalid type; expected " + kind)
  if "enum" in rule { assert(value in rule.enum, message: where + " is not an allowed value") }
  if "const" in rule { assert(value == rule.const, message: where + " has an unsupported version") }
  if "pattern" in rule { assert(value.match(regex(rule.pattern)) != none, message: where + " has an invalid format") }
  if "minLength" in rule { assert(value.len() >= rule.minLength, message: where + " must not be empty") }
  if "minimum" in rule { assert(value >= rule.minimum, message: where + " is below the minimum") }
  if "maximum" in rule { assert(value <= rule.maximum, message: where + " exceeds the maximum") }
  if kind == "object" {
    let fields = rule.at("properties", default: (:))
    for key in rule.at("required", default: ()) { assert(key in value, message: where + " is missing field: " + key) }
    let result = (:)
    for (key, child) in value {
      let child-rule = fields.at(key, default: rule.at("additionalProperties", default: false))
      assert(type(child-rule) == dictionary, message: where + " contains an unknown field: " + key)
      result.insert(key, decode(child, child-rule, where + "." + key, native: native))
    }
    result
  } else if kind == "array" {
    value.enumerate().map(((i, child)) => decode(child, rule.items, where + "[" + str(i) + "]", native: native))
  } else if special == "length" { length-value(value, where) }
  else if special == "alignment" {
    (left: left, center: center, right: right, top: top, bottom: bottom).at(value)
  } else { value }
}

#let decode-layout(value) = decode(value, schema.at("$defs").layout, "layout", native: true)

// Legacy short IDs remain aliases; new presets use category/name or explicit JSON paths.
#let preset-path(reference) = {
  if reference.ends-with(".json") {
    return if reference.starts-with("/") { reference } else { "/" + reference }
  }
  let aliases = (
    bachelor: "dissertation/bachelor", "life-sciences": "dissertation/life-sciences",
    master: "dissertation/master", "master-2024": "dissertation/master-2024",
    journal: "journal/journal", "journal-lite": "journal/journal-lite",
  )
  "/presets/" + aliases.at(reference, default: reference) + ".json"
}

#let load-preset(reference, seen: ()) = {
  assert(type(reference) == str and reference.len() > 0, message: "preset must be a built-in ID or a JSON file path")
  let path = preset-path(reference)
  assert(path not in seen, message: "Cyclic preset inheritance: " + path)
  assert(seen.len() < 16, message: "Preset inheritance is too deep")
  let raw = decode(json(path), schema, path)
  let parent = if "extends" in raw { load-preset(raw.extends, seen: seen + (path,)) }
    else { (layout: (:), sources: (), notes: ()) }
  let kind = raw.at("kind", default: parent.at("kind", default: "thesis"))
  assert("kind" not in parent or parent.kind == kind, message: "Presets cannot inherit across document kinds")
  assert(not path.starts-with("/presets/dissertation/") or kind == "thesis",
    message: "Dissertation presets must use kind thesis")
  assert(not path.starts-with("/presets/journal/") or kind == "journal",
    message: "Journal presets must use kind journal")
  let degree = raw.at("degree", default: parent.at("degree", default: none))
  assert(if kind == "journal" { degree == none } else { degree in ("bachelor", "master") },
    message: path + " must specify a thesis degree, or use kind journal without a degree")
  assert("degree" not in parent or parent.degree == degree, message: "Presets cannot inherit across degrees")
  (
    name: raw.name, path: path, kind: kind, degree: degree,
    layout: merge(parent.layout, raw.layout),
    sources: parent.sources + raw.at("sources", default: ()),
    notes: parent.notes + raw.at("notes", default: ()),
  )
}

#let validate-layout(layout, degree) = {
  for key in schema.at("x-required-layout").at(degree) {
    assert(key in layout, message: "Preset is missing layout field: " + key)
  }
  for key in ("margin",) + if degree == "master" { ("summary-margin",) } else { () } {
    for side in ("top", "bottom", "left", "right") {
      assert(side in layout.at(key), message: key + " is missing margin: " + side)
    }
  }
}
