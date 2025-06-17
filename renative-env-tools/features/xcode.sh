#!/bin/bash
name="Xcode CLI Tools"
fix_cmd="xcode-select --install"

if xcode-select -p >/dev/null 2>&1; then
  echo "✔ $name installed"
  append_report "$name" "installed" "present" false ""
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
