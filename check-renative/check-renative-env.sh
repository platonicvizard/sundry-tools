#!/bin/bash

# Environment status JSON file
REPORT_FILE="renative-env-report.json"
declare -A REPORT

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Flags
DRY_RUN=false
PROJECT_PATH=""

# JSON builder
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
  echo -e "\n📝 Environment status written to ${YELLOW}$REPORT_FILE${NC}"
}

usage() {
  echo -e "${YELLOW}ReNative Environment Checker${NC}"
  echo ""
  echo "Usage:"
  echo "  ./check-renative-env.sh [options]"
  echo ""
  echo "Options:"
  echo "  --help                    Show help message"
  echo "  --dry-run                 Only print commands to run, do not execute"
  echo "  --project <path>          Analyze environment requirements for a ReNative project"
  echo ""
  echo "Examples:"
  echo "  ./check-renative-env.sh --dry-run"
  echo "  ./check-renative-env.sh --project ./my-app"
  exit 0
}

maybe_exec() {
  if [ "$DRY_RUN" = true ]; then
    echo "[Dry Run] $*"
  else
    eval "$@"
  fi
}

prompt_to_fix() {
  local name=$1
  local fix_cmd=$2
  echo "Do you want to attempt auto-fix for ${name}? (y/n)"
  read -r fix_choice
  if [[ $fix_choice == "y" ]]; then
    maybe_exec "$fix_cmd"
  else
    echo -e "🔧 Manual fix:\n  $fix_cmd"
  fi
}

# Version checks
check_version() {
  local name=$1
  local cmd=$2
  local fix_cmd=$3

  if command -v "$cmd" >/dev/null 2>&1; then
    local version=$($cmd --version 2>&1 | grep -Eo '[0-9]+\.[0-9]+' | head -1)
    printf "${GREEN}[✔] $name: $version${NC}\n"
    append_report "$name" "installed" "$version" false ""
  else
    printf "${RED}[✘] $name not found.${NC}\n"
    append_report "$name" "missing" "n/a" true "$fix_cmd"
    prompt_to_fix "$name" "$fix_cmd"
  fi
}

check_android_sdk() {
  if [ -d "$HOME/Library/Android/sdk" ] || [ -n "$ANDROID_HOME" ]; then
    printf "${GREEN}[✔] Android SDK found.${NC}\n"
    append_report "Android SDK" "installed" "detected" false ""
  else
    local fix_cmd="Install manually from: https://developer.android.com/studio"
    printf "${RED}[✘] Android SDK not found.${NC}\n"
    append_report "Android SDK" "missing" "n/a" true "$fix_cmd"
    echo "Would you like to open the install page in your browser? (y/n)"
    read -r answer
    if [[ $answer == "y" ]]; then
      maybe_exec "open https://developer.android.com/studio"
    fi
  fi
}

check_xcode_cli() {
  if xcode-select -p >/dev/null 2>&1; then
    printf "${GREEN}[✔] Xcode CLI tools installed.${NC}\n"
    append_report "Xcode CLI" "installed" "present" false ""
  else
    local fix_cmd="xcode-select --install"
    printf "${RED}[✘] Xcode CLI tools not found.${NC}\n"
    append_report "Xcode CLI" "missing" "n/a" true "$fix_cmd"
    prompt_to_fix "Xcode CLI Tools" "$fix_cmd"
  fi
}

check_project_env() {
  local path="$1"

  if [ ! -d "$path" ]; then
    echo -e "${RED}❌ Error: Directory does not exist: $path${NC}"
    echo "💡 Tip: Use an absolute or relative path to your ReNative project."
    exit 1
  fi

  local config_file="$path/renative.json"

  if [ ! -f "$config_file" ]; then
    echo -e "${YELLOW}⚠️  renative.json not found in the specified directory.${NC}"
    echo "Would you like to initialize a new ReNative project in this path? (y/n)"
    read -r init_choice
    if [[ $init_choice == "y" ]]; then
      echo "Running: rnv new"
      cd "$path" || exit
      maybe_exec "rnv new"
      return
    else
      echo -e "${RED}Cannot continue without renative.json. Exiting.${NC}"
      exit 1
    fi
  fi

  if ! jq empty "$config_file" >/dev/null 2>&1; then
    echo -e "${RED}❌ Error: renative.json is not a valid JSON file.${NC}"
    exit 1
  fi

  echo -e "\n📂 Checking project dependencies in: ${YELLOW}${path}${NC}"
  local platforms
  platforms=$(jq -r '.platforms | keys[]' "$config_file" 2>/dev/null)

  if [ -z "$platforms" ]; then
    echo -e "${RED}No platforms defined in renative.json.${NC}"
    exit 1
  fi

  echo "Detected platforms: $platforms"
  for platform in $platforms; do
    case $platform in
      android)
        check_version "Java (JDK)" "java" "brew install openjdk@17"
        check_android_sdk
        ;;
      ios | macos | tvos)
        check_xcode_cli
        ;;
      web | windows | electron)
        check_version "Node.js" "node" "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
        ;;
    esac
  done
}


# Parse args
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --help) usage ;;
    --dry-run) DRY_RUN=true ;;
    --project)
      shift
      PROJECT_PATH=$1
      ;;
    *) echo "Unknown argument: $1"; usage ;;
  esac
  shift
done

echo "🔍 Starting environment check..."

check_version "Node.js" "node" "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
check_version "npm" "npm" "brew install npm"
check_version "Java (JDK)" "java" "brew install openjdk@17"
check_version "Watchman" "watchman" "brew install watchman"
check_version "Python3" "python3" "brew install python"
check_xcode_cli
check_android_sdk

if [ -n "$PROJECT_PATH" ]; then
  check_project_env "$PROJECT_PATH"
fi

write_json_report

echo -e "\n✅ ${GREEN}Environment check completed.${NC}"
