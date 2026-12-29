#!/usr/bin/env bash
# ライブラリの「使えない書き方」に付いているメッセージを、サイトから引ける表にする。
#
# 実行時の `as?` は「利用できない準拠」も準拠として通してしまうので、サイトはこの表と合わせて判定する。
# 表はライブラリのソースから毎回作り、コミットしない。
set -euo pipefail
cd "$(dirname "$0")/.."

output=Sources/SentenceBuilder/LibraryMessages.generated.swift
find ../Sources/EnglishGrammarKit -name '*.swift' | LC_ALL=C sort | xargs awk '
  function emit(key) { if (!(key in seen)) { seen[key] = 1; printf "  \"%s\": %s,\n", key, message } }
  BEGIN { print "// Scripts/generate-messages.sh が作るファイルです。手で直しません。\n\nlet libraryMessages: [String: String] = [" }
  FNR == 1 { header = ""; message = "" }
  /@available\(\*, unavailable, message: "/ {
    message = $0
    sub(/^.*message: /, "", message); sub(/\)[ ]*$/, "", message)
    next
  }
  # 準拠: extension Determined: SingularCountForm {}
  /^extension / || /^public (enum|struct|protocol) / {
    header = $0; sub(/^(extension|public enum|public struct|public protocol) /, "", header); sub(/ *\{.*$/, "", header)
    if (message != "" && index(header, ": ")) {
      type = header; sub(/:.*$/, "", type)
      rules = header; sub(/^[^:]*: /, "", rules); sub(/ where .*$/, "", rules)
      count = split(rules, rule, /, */)
      for (i = 1; i <= count; i++) emit(type ": " rule[i])
      message = ""
    }
    next
  }
  # 関数: 囲んでいるextensionと、引数までの宣言
  message != "" && /func |init/ {
    member = $0; sub(/^ */, "", member); sub(/ *(->|\{).*$/, "", member)
    emit(header " / " member)
    message = ""
  }
  END { print "]" }
' >"$output"
echo "$(grep -c '^  "' "$output") messages"
