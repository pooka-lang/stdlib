#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
set -eu

stdlib=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

project="$scratch/project"
mkdir -p "$project/src" "$project/priv/nested"
ln -s "$stdlib" "$project/stdlib"
cat > "$project/pooka.toml" <<'TOML'
name = "resource_demo"
version = "1.0.0"

[dependencies]
pooka_stdlib = { path = "stdlib" }
TOML
printf 'a resource λ' > "$project/priv/nested/λ.txt"
printf '\377' > "$project/priv/raw.bin"
cat > "$project/src/main.pooka" <<'POOKA'
module main

import pooka/io
import pooka/resource

main() {
  let assert Ok("a resource λ") = resource.read_text("resource_demo", "nested/λ.txt")
  let assert Ok(<<255>>) = resource.read("resource_demo", "raw.bin")
  let assert Error(_) = resource.read_text("resource_demo", "raw.bin")
  let assert Error(_) = resource.read("resource_demo", "missing.txt")
  io.println("Resource reads passed.")
}
POOKA

(
  cd "$project"
  pooka run > "$scratch/development"
  pooka export escript
  pooka export shipment
)
grep -Fxq 'Resource reads passed.' "$scratch/development"
mv "$project/build/resource_demo" "$scratch/standalone"
mv "$project/build/shipment" "$scratch/shipment"
rm -rf "$project"
cd "$scratch"
test "$(./standalone)" = 'Resource reads passed.'
test "$(./shipment/entrypoint.sh run)" = 'Resource reads passed.'
