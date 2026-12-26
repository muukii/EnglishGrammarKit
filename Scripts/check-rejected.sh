#!/usr/bin/env bash
# Checks that ungrammatical code doesn't compile, and that it fails for the expected reason.
# Run `swift build` first.
set -uo pipefail
cd "$(dirname "$0")/.."

modules="$(swift build --show-bin-path)/Modules"
typecheck() { swiftc -typecheck -swift-version 6 -I "$modules" "$1" 2>&1; }

if ! output="$(typecheck Rejected/_Control.swift)"; then
  echo "The control file doesn't compile, so the results below would mean nothing."
  echo "$output"
  exit 1
fi

failures=0
count=0
for file in Rejected/[!_]*.swift; do
  count=$((count + 1))
  expected="$(sed -n 's|^// expect: ||p' "$file")"
  if output="$(typecheck "$file")"; then
    echo "✘ $file compiled, but it shouldn't"
    failures=$((failures + 1))
  elif ! grep -E "error:|note: candidate" <<<"$output" | grep -qF -- "$expected"; then
    echo "✘ $file failed, but the error doesn't mention \"$expected\""
    echo "$output"
    failures=$((failures + 1))
  else
    echo "✔ $(basename "$file" .swift): $(grep -m1 -o 'error:.*' <<<"$output")"
  fi
done

echo "$((count - failures)) of $count rejected as expected"
[[ $failures -eq 0 ]]
