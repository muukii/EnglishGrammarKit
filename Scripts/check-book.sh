#!/usr/bin/env bash
# Checks the examples in the DocC book and in the README.
#
# In a ```swift block, a comment ends an example and says what to expect from the code above it:
#
#     // → She left.        the text of the sentence
#     // 型: SV<She>        the type of the value
#     // error: 限定詞が…   the compiler rejects the code with this message
#
# Any other code only has to compile.
set -uo pipefail
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Its own build, so that objects left over in .build can't get in the way.
find Sources/EnglishGrammarKit -name '*.swift' -print0 |
  xargs -0 swiftc -swift-version 6 -parse-as-library -module-name EnglishGrammarKit \
    -emit-library -static -emit-module -emit-module-path "$work/EnglishGrammarKit.swiftmodule" -o "$work/libEnglishGrammarKit.a" ||
  exit 1

# Splits the examples into files: correct ones into one program, wrong ones and plain code into one file each.
awk -v work="$work" '
  function flush_code(kind, expected,   file) {
    if (code ~ /^[ \n]*$/) { code = ""; return }
    if (kind == "text" || kind == "type") {
      gsub(/"/, "\\\"", expected)
      printf "%s(\"%s\", \"%s\",\n%s)\n", kind, place, expected, code >> (work "/main.swift")
    } else {
      file = sprintf("%s/%s-%03d.swift", work, kind, ++count)
      print "// place: " place > file
      if (kind == "error") print "// expect: " expected > file
      print "import EnglishGrammarKit\n" (kind == "error" ? "let example =" : "") > file
      print code > file
      close(file)
    }
    code = ""
  }
  /^```swift$/ { inside = 1; code = ""; next }
  /^```/ { if (inside) flush_code("plain", ""); inside = 0; next }
  !inside { next }
  /^\/\/ → / { flush_code("text", substr($0, length("// → ") + 1)); next }
  /^\/\/ 型: / { flush_code("type", substr($0, length("// 型: ") + 1)); next }
  /^\/\/ error: / { flush_code("error", substr($0, length("// error: ") + 1)); next }
  { if (code ~ /^[ \n]*$/) place = FILENAME ":" FNR; code = code $0 "\n" }
' Sources/EnglishGrammarKit/EnglishGrammarKit.docc/*.md README.md

cat >"$work/support.swift" <<'SWIFT'
import EnglishGrammarKit

nonisolated(unsafe) var checked = 0
nonisolated(unsafe) var failures = 0

func expect(_ place: String, _ expected: String, _ actual: String) {
  checked += 1
  if actual != expected {
    failures += 1
    print("✘ \(place)\n    expected: \(expected)\n    actual:   \(actual)")
  }
}
func text(_ place: String, _ expected: String, _ sentence: some Sentence) {
  expect(place, expected, sentence.render().text)
}
func type(_ place: String, _ expected: String, _ value: some Constituent) {
  expect(place, expected, String(describing: Swift.type(of: value)))
}
SWIFT
{ echo "import EnglishGrammarKit"; cat "$work/main.swift"; echo 'print("\(checked - failures) of \(checked) correct examples")'; echo "if failures > 0 { fatalError() }"; } >"$work/program.swift"
mv "$work/program.swift" "$work/main.swift"

failed=0
if ! swiftc -swift-version 6 -I "$work" -L "$work" -lEnglishGrammarKit \
  "$work/main.swift" "$work/support.swift" -o "$work/book" || ! "$work/book"; then
  failed=1
fi

check() {
  local expected output
  expected="$(sed -n 's|^// expect: ||p' "$1")"
  output="$(swiftc -typecheck -swift-version 6 -I "$modules" "$1" 2>&1)"
  if [[ -z "$expected" ]]; then
    grep -q "error:" <<<"$output" || return 0
  else
    grep "error:" <<<"$output" | grep -qF -- "$expected" && return 0
  fi
  echo "✘ $(sed -n 's|^// place: ||p' "$1"): expected ${expected:-no error}"
  grep "error:" <<<"$output" | head -3
  return 1
}
export -f check
export modules="$work"
others="$(find "$work" -name 'error-*.swift' -o -name 'plain-*.swift' | sort)"
if ! xargs -P "$(getconf _NPROCESSORS_ONLN)" -I{} bash -c 'check "$1" || exit 1' _ {} <<<"$others"; then failed=1; fi
echo "$(grep -c error- <<<"$others") wrong examples and $(grep -c plain- <<<"$others") declarations checked"
exit "$failed"
