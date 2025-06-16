#!/usr/bin/env bash

# Ensure Bash 4.0 or higher is used (associative arrays required)
if (( BASH_VERSINFO[0] < 4 )); then
  echo "❌ Bash version ${BASH_VERSION} is not supported."
  echo "👉 Please run this script with Bash 4.0 or higher."

  if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "💡 macOS users: You can install Bash 5 via Homebrew:"
    echo "    brew install bash"
    echo "Then run the script using:"
    echo "    /opt/homebrew/bin/bash ./check-renative-env.sh"
  fi

  exit 1
fi


FEATURES_DIR="./features"
REPORT_FILE="renative-env-report.json"
declare -A REPORT
DRY_RUN=false
PROJECT_PATH=""

usage() {
  echo "Usage: ./check-renative-env.sh [--dry-run] [--project <path>] [--help]"
  exit 0
}

maybe_exec() {
  if [[ "$1" == *"<your_"* ]]; then
    echo "⚠️ Skipping invalid or placeholder command: $1"
    return
  fi

  if [ "$DRY_RUN" = true ]; then
    echo "[Dry Run] $*"
  else
    eval "$@"
  fi
}


append_report() {
  local key=$1
  local status=$2
  local version=$3
  local fixable=$4
  local fix_command=$5
  REPORT["$key"]="{
    \"status\": \"$status\",
    \"version\": \"$version\",
    \"fixable\": $fixable,
    \"fix_command\": \"$fix_command\"
  }"
}

write_json_report() {
  echo "{" > "$REPORT_FILE"
  local first=true
  for key in "${!REPORT[@]}"; do
    $first || echo "," >> "$REPORT_FILE"
    echo "  \"$key\": ${REPORT[$key]}" >> "$REPORT_FILE"
    first=false
  done
  echo "}" >> "$REPORT_FILE"
  echo -e "\n📝 Environment status written to $REPORT_FILE"
}

# Parse CLI flags
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --help) usage ;;
    --dry-run) DRY_RUN=true ;;
    --project) shift; PROJECT_PATH=$1 ;;
    *) echo "Unknown option: $1"; usage ;;
  esac
  shift
done

# Load and run each feature script
for feature_file in "$FEATURES_DIR"/*.sh; do
  source "$feature_file"
done

write_json_report
