#!/usr/bin/env bash

INDEX_FILE="./features/features.json"
DOC_FILE="./features/README.md"

if [ ! -f "$INDEX_FILE" ]; then
  echo "❌ features.json not found. Run ./generate-feature.sh first."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "❌ 'jq' is required but not installed."
  echo "Install it using: brew install jq"
  exit 1
fi

echo "# ✅ ReNative Environment Feature Checks" > "$DOC_FILE"
echo "" >> "$DOC_FILE"
echo "This document is automatically generated from \`features/features.json\`. It lists all environment features being validated and auto-fixable by the \`check-renative-env.sh\` CLI." >> "$DOC_FILE"
echo "" >> "$DOC_FILE"
echo "| Feature Key | Display Name | Command | Auto Fix Command |" >> "$DOC_FILE"
echo "|-------------|--------------|---------|------------------|" >> "$DOC_FILE"

jq -r 'to_entries[] | "| `" + .key + "` | " + .value.name + " | `" + .value.command + "` | `" + .value.fix_command + "` |"' "$INDEX_FILE" >> "$DOC_FILE"

echo "✅ Documentation generated: $DOC_FILE"
