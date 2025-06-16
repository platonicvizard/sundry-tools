#!/bin/bash
name="Node.js"
cmd="node"
fix_cmd="curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"

if command -v "$cmd" >/dev/null 2>&1; then
  version=$($cmd --version | grep -oE "[0-9]+\.[0-9]+(\.[0-9]+)?" | head -1)
  echo "✔ $name $version"
  append_report "$name" "installed" "$version" false ""
else
  echo "✘ $name not found."
  append_report "$name" "missing" "n/a" true "$fix_cmd"
  echo "Install $name? (y/n)"
  read -r choice
  if [[ $choice == "y" ]]; then
    maybe_exec "$fix_cmd"
  else
    echo "Manual fix: $fix_cmd"
  fi
fi
