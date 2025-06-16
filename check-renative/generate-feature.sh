#!/usr/bin/env bash

FEATURES_DIR="./features"
INDEX_FILE="${FEATURES_DIR}/features.json"

if [ -z "$1" ]; then
  echo "❌ Usage: ./generate-feature.sh <feature-name>"
  exit 1
fi

TOOL_NAME=$1
FILE_NAME="${TOOL_NAME}.sh"
FEATURE_FILE="${FEATURES_DIR}/${FILE_NAME}"
CAMEL_CASE_NAME=$(echo "$TOOL_NAME" | sed -E 's/(^|-)(\w)/\U\2/g')

# Known tools
declare -A known_cmds=(
  [docker]="docker"
  [git]="git"
  [jq]="jq"
  [yarn]="yarn"
  [pnpm]="pnpm"
  [nvm]="nvm"
  [brew]="brew"
)

declare -A known_installs=(
  [docker]="brew install --cask docker"
  [git]="brew install git"
  [jq]="brew install jq"
  [yarn]="brew install yarn"
  [pnpm]="brew install pnpm"
  [nvm]="curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
  [brew]="/bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
)

# Create directory if needed
if [ ! -d "$FEATURES_DIR" ]; then
  mkdir -p "$FEATURES_DIR"
  echo "📁 Created features directory."
fi

# Overwrite check
if [ -f "$FEATURE_FILE" ]; then
  echo "⚠️  Feature already exists: $FEATURE_FILE"
  echo -n "Do you want to overwrite it? (y/n): "
  read -r OVERWRITE
  if [[ "$OVERWRITE" != "y" ]]; then
    echo "❌ Aborted. Feature not overwritten."
    exit 0
  fi
  echo "📝 Overwriting existing feature..."
fi

# Resolve values
cmd="${known_cmds[$TOOL_NAME]:-<your_command_here>}"
fix_cmd="${known_installs[$TOOL_NAME]:-<your_fix_command_here>}"

# Write feature file
cat <<EOF > "$FEATURE_FILE"
#!/usr/bin/env bash
name="${CAMEL_CASE_NAME}"
cmd="${cmd}"
fix_cmd="${fix_cmd}"

if command -v "\$cmd" >/dev/null 2>&1; then
  version=\$("\$cmd" --version | grep -oE "[0-9]+\.[0-9]+(\.[0-9]+)?" | head -1)
  echo "✔ \$name \$version"
  append_report "\$name" "installed" "\$version" false ""
else
  echo "✘ \$name not found."
  append_report "\$name" "missing" "n/a" true "\$fix_cmd"
  echo "Install \$name? (y/n)"
  read -r choice
  if [[ \$choice == "y" ]]; then
    maybe_exec "\$fix_cmd"
  else
    echo "Manual fix: \$fix_cmd"
  fi
fi
EOF

chmod +x "$FEATURE_FILE"
echo "✅ Feature script ready: $FEATURE_FILE"

# Update features.json index
if [ ! -f "$INDEX_FILE" ]; then
  echo "{}" > "$INDEX_FILE"
fi

# Add or update entry using jq (must be installed)
if command -v jq >/dev/null 2>&1; then
  TMP_FILE=$(mktemp)
  jq --arg key "$TOOL_NAME" --arg name "$CAMEL_CASE_NAME" --arg cmd "$cmd" --arg fix "$fix_cmd" \
    '.[$key] = { "name": $name, "command": $cmd, "fix_command": $fix }' "$INDEX_FILE" > "$TMP_FILE" && mv "$TMP_FILE" "$INDEX_FILE"
  echo "📄 Updated index: $INDEX_FILE"
else
  echo "⚠️  jq not found. Skipping index update."
fi

# Auto-generate documentation
if [ -f "./generate-feature-docs.sh" ]; then
  ./generate-feature-docs.sh
fi