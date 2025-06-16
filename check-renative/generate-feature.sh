#!/bin/bash

FEATURES_DIR="./features"

if [ -z "$1" ]; then
  echo "❌ Usage: ./generate-feature.sh <feature-name>"
  exit 1
fi

FEATURE_NAME=$1
FILE_NAME="${FEATURE_NAME}.sh"
FEATURE_FILE="${FEATURES_DIR}/${FILE_NAME}"
CAMEL_CASE_NAME=$(echo "$FEATURE_NAME" | sed -E 's/(^|-)(\w)/\U\2/g')

if [ ! -d "$FEATURES_DIR" ]; then
  mkdir -p "$FEATURES_DIR"
  echo "📁 Created features directory."
fi

# Check if file exists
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

# Create or overwrite file
cat <<EOF > "$FEATURE_FILE"
#!/bin/bash
name="${CAMEL_CASE_NAME}"
cmd="<your_command_here>"
fix_cmd="<your_fix_command_here>"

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
