#!/usr/bin/env bash

FEATURES_DIR="./features"

if [ -z "$1" ]; then
  echo "❌ Usage: ./generate-feature.sh <feature-name>"
  exit 1
fi

TOOL_NAME=$1
FILE_NAME="${TOOL_NAME}.sh"
FEATURE_FILE="${FEATURES_DIR}/${FILE_NAME}"
CAMEL_CASE_NAME=$(echo "$TOOL_NAME" | sed -E 's/(^|-)(\w)/\U\2/g')

# Known tools with commands and installers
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

# Create directory if missing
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

# Detect values
cmd="${known_cmds[$TOOL_NAME]:-<your_command_here>}"
fix_cmd="${known_installs[$TOOL_NAME]:-<your_fix_command_here>}"

# Create feature script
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
echo "✅ Feature ready: $FEATURE_FILE"
