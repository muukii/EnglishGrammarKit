#!/usr/bin/env bash
# Checks that ungrammatical code doesn't compile, and that it fails for the expected reason.
# Pass --verbose to print the compiler's messages.
set -uo pipefail
cd "$(dirname "$0")/.."

results="$(mktemp -d)"
trap 'rm -rf "$results"' EXIT

modules="$results/modules"
mkdir "$modules"
find Sources/EnglishGrammarKit -name '*.swift' -print0 |
  xargs -0 swiftc -swift-version 6 -parse-as-library -module-name EnglishGrammarKit \
    -emit-module -emit-module-path "$modules/EnglishGrammarKit.swiftmodule" || exit 1

typecheck() { swiftc -typecheck -swift-version 6 -I "$modules" "$1" 2>&1; }

if ! output="$(typecheck Rejected/_Control.swift)"; then
  echo "The control file doesn't compile, so the results below would mean nothing."
  echo "$output"
  exit 1
fi

check() {
  local file="$1" name expected output
  name="${file#Rejected/}"
  name="${name%.swift}"
  expected="$(sed -n 's|^// expect: ||p' "$file")"
  if output="$(typecheck "$file")"; then
    echo "✘ $name compiled, but it shouldn't"
    return 1
  elif ! grep -E "error:|note: candidate" <<<"$output" | grep -qF -- "$expected"; then
    echo "✘ $name failed, but the error doesn't mention \"$expected\""
    echo "$output"
    return 1
  fi
  echo "✔ $name: $(sed -n 's|^// \*||p' "$file")"
  [[ "$verbose" == 1 ]] && grep -m1 -o 'error:.*' <<<"$output" | sed 's/^/    /'
  return 0
}
export -f check typecheck
export modules
verbose=0
[[ "${1:-}" == "--verbose" ]] && verbose=1
export verbose

find Rejected -mindepth 2 -name '*.swift' | sort |
  xargs -P "$(getconf _NPROCESSORS_ONLN)" -I{} bash -c 'check "$1" || echo "$1" >>"$2/failed"' _ {} "$results" |
  tee "$results/log"

count="$(grep -c '^[✔✘]' "$results/log")"
failures=0
[[ -f "$results/failed" ]] && failures="$(wc -l <"$results/failed" | tr -d ' ')"
# Every example has to back a rule in the catalogue, and the other way round.
catalogue="Sources/EnglishGrammarKit/EnglishGrammarKit.docc/Rules.md"
if ! difference="$(diff \
  <(find Rejected -mindepth 2 -name '*.swift' | sed 's|^Rejected/||; s|\.swift$||' | sort) \
  <(grep -oE '`[A-Z][A-Za-z]+/[A-Za-z]+`' "$catalogue" | tr -d '`' | sort -u))"; then
  echo "✘ The examples and the catalogue don't match:"
  echo "$difference"
  failures=$((failures + 1))
fi

echo "$((count - failures)) of $count rejected as expected"
[[ "$failures" == 0 && "$count" -gt 0 ]]
