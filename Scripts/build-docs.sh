#!/usr/bin/env bash
# Builds the DocC book as a static website.
#
#     Scripts/build-docs.sh <output directory> [base path]
#
# The base path is the folder the site is served from. On GitHub Pages, that is the name of the repository.
set -euo pipefail
output="${1:?usage: Scripts/build-docs.sh <output directory> [base path]}"
[[ "$output" == /* ]] || output="$PWD/$output"
base="${2:-}"

# DocC replaces the whole output directory, so only an empty one or an earlier build of the book may go.
if [[ -e "$output" && ! -f "$output/data/documentation/englishgrammarkit.json" ]] &&
  [[ ! -d "$output" || -n "$(ls -A "$output")" ]]; then
  echo "error: $output already holds something other than the book" >&2
  exit 1
fi

cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

mkdir "$work/symbols"
find Sources/EnglishGrammarKit -name '*.swift' -print0 |
  xargs -0 swiftc -swift-version 6 -parse-as-library -module-name EnglishGrammarKit \
    -emit-module -emit-module-path "$work/EnglishGrammarKit.swiftmodule" \
    -emit-symbol-graph -emit-symbol-graph-dir "$work/symbols"

# On a Mac, docc is inside Xcode and not on the PATH.
docc=(docc)
command -v docc >/dev/null || docc=(xcrun docc)

"${docc[@]}" convert Sources/EnglishGrammarKit/EnglishGrammarKit.docc \
  --additional-symbol-graph-dir "$work/symbols" \
  --fallback-display-name EnglishGrammarKit \
  --fallback-bundle-identifier EnglishGrammarKit \
  --transform-for-static-hosting \
  ${base:+--hosting-base-path "$base"} \
  --warnings-as-errors \
  --output-path "$output"

# DocC puts the contents page under /documentation/, so the top of the site leads there.
cat > "$output/index.html" <<'HTML'
<!doctype html>
<html lang="ja">
<head>
<meta charset="utf-8">
<title>EnglishGrammarKit</title>
<meta http-equiv="refresh" content="0; url=documentation/englishgrammarkit/">
</head>
<body><a href="documentation/englishgrammarkit/">EnglishGrammarKitの目次へ</a></body>
</html>
HTML
