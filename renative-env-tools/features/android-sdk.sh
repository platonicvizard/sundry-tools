#!/bin/bash
name="Android SDK"
fix_cmd="https://developer.android.com/studio"

if [ -d "$HOME/Library/Android/sdk" ] || [ -n "$ANDROID_HOME" ]; then
  echo "✔ $name detected"
  append_report "$name" "installed" "detected" false ""
else
  echo "✘ $name not found."
  append_report "$name" "missing" "n/a" true "$fix_cmd"
  echo "Would you like to open the install instructions in your browser? (y/n)"
  read -r choice
  if [[ $choice == "y" ]]; then
    maybe_exec "open $fix_cmd"
  else
    echo "Manual fix: $fix_cmd"
  fi
fi
