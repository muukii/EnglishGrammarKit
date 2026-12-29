#!/usr/bin/env bash
# サイトの答えが、Swiftのコンパイラと合うかを確かめる。
#
# サイトは、文法に合うかを実行時に調べている。同じ文をSwiftで書いて本当にコンパイルし、
# 通る文は英文と型が、通らない文はエラーの説明が、サイトと同じになるかを見る。
set -uo pipefail
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

Scripts/generate-messages.sh
swift build --product site-tool || exit 1
tool="$(swift build --show-bin-path)/site-tool"
"$tool" cases "$work" || exit 1

find ../Sources/EnglishGrammarKit -name '*.swift' -print0 |
  xargs -0 swiftc -swift-version 6 -parse-as-library -module-name EnglishGrammarKit \
    -emit-library -static -emit-module -emit-module-path "$work/EnglishGrammarKit.swiftmodule" -o "$work/libEnglishGrammarKit.a" ||
  exit 1

typecheck() { swiftc -typecheck -swift-version 6 -diagnostic-style llvm -I "$(dirname "$1")" "$1" >"${1%.swift}.log" 2>&1; }
export -f typecheck
find "$work" -name 'wrong*.swift' -print0 | xargs -0 -P "$(getconf _NPROCESSORS_ONLN)" -I{} bash -c 'typecheck "$1"' _ {}

failed=0
swiftc -swift-version 6 -j "$(getconf _NPROCESSORS_ONLN)" -I "$work" -L "$work" -lEnglishGrammarKit \
  "$work"/correct*.swift "$work/check.swift" "$work/main.swift" -o "$work/sentences" && "$work/sentences" || failed=1
"$tool" compare "$work" || failed=1
exit "$failed"
