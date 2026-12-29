#!/usr/bin/env bash
# サイトを作る。
#
#     Site/Scripts/build.sh <output directory>
#
# SwiftのWasm用SDKが要る。Swift本体とSDKは、同じバージョンにする。
# 入れ方: https://www.swift.org/documentation/articles/wasm-getting-started.html
set -euo pipefail
output="${1:?usage: Site/Scripts/build.sh <output directory>}"
mkdir -p "$output"
output="$(cd "$output" && pwd)"
cd "$(dirname "$0")/.."

sdk="${SWIFT_SDK:-$(swift sdk list | grep -E '_wasm$' | tail -1)}"
[[ -n "$sdk" ]] || { echo "error: no Swift SDK for Wasm is installed" >&2; exit 1; }

Scripts/generate-messages.sh
options=(--swift-sdk "$sdk" --configuration release --product GrammarSite -Xswiftc -Osize)
swift build "${options[@]}"
cp "$(swift build "${options[@]}" --show-bin-path)/GrammarSite.wasm" web/* "$output/"
echo "GrammarSite.wasm: $(wc -c <"$output/GrammarSite.wasm") bytes, $(gzip -9c "$output/GrammarSite.wasm" | wc -c) gzipped"
