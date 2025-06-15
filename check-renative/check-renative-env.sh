#!/bin/bash

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Flags
DRY_RUN=false
PROJECT_PATH=""

usage() {
  echo -e "${YELLOW}ReNative Environment Checker${NC}"
  echo ""
  echo "Usage:"
  echo "  ./check-renative-env.sh [options]"
  echo ""
  echo "Options:"
  echo "  --help                    Show this help message"
  echo "  --dry-run                 Show what would be executed without actually performing actions"
  echo "  --project <path>          Provide path to ReNative project to validate environment dependencies"
  echo ""
  echo "Examples:"
  echo "  ./check-renative-env.sh --dry-run"
  echo "  ./check-renative-env.sh --project ./MyReNativeApp"
  echo ""
  echo "Details:"
  echo "  --project <path>          Parses renative.json and other config files to detect required platforms"
  echo "                            Then checks if the environment is ready to build for those platforms"
  exit 0
}

maybe_exec() {
  if [ "$DRY_RUN" = true ]; then
    echo "[Dry Run] $*"
  else
    eval "$@"
  fi
}

# Install functions
install_node() {
  echo "Installing Node.js with nvm..."
  maybe_exec 'curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash'
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  maybe_exec 'nvm install --lts'
}

install_java() {
  echo "Installing Java JDK via Homebrew..."
  maybe_exec 'brew install openjdk@17'
}

install_watchman() {
  echo "Installing Watchman via Homebrew..."
  maybe_exec 'brew install watchman'
}

install_python3() {
  echo "Installing Python3 via Homebrew..."
  maybe_exec 'brew install python'
}

install_android_studio() {
  echo "Please install Android Studio manually:"
  echo "https://developer.android.com/studio"
}

install_xcode_cli() {
  echo "Installing Xcode CLI Tools..."
  maybe_exec 'xcode-select --install'
}

# Version check
check_version() {
  local name=$1
  local cmd=$2

  if command -v "$cmd" >/dev/null 2>&1; then
    local version=$($cmd --version 2>&1 | grep -Eo '[0-9]+\.[0-9]+' | head -1)
    printf "${GREEN}[✔] $name: $version${NC}\n"
  else
    printf "${RED}[✘] $name not found.${NC}\n"
    echo "Do you want to install $name? (y/n)"
    read -r choice
    if [[ $choice == "y" ]]; then
      install_$name
    fi
  fi
}

# Project-based validation
check_project_env() {
  local path="$1"
  echo -e "\n📂 Checking project dependencies in: ${YELLOW}${path}${NC}"
  local config_file="$path/renative.json"

  if [ ! -f "$config_file" ]; then
    echo -e "${RED}Error: renative.json not found in the specified path.${NC}"
    exit 1
  fi

  local platforms
  platforms=$(grep -o '"platforms":[^{]*{[^}]*}' "$config_file" | grep -oE '"[a-zA-Z0-9_]+"(?=:)' | tr -d '"' | tr '\n' ' ')

  echo "Detected platforms: $platforms"

  for platform in $platforms; do
    case $platform in
      android)
        check_version "Java (JDK)" "java"
        check_android_sdk
        ;;
      ios | macos | tvos)
        check_version "Xcode CLI Tools" "xcode-select"
        ;;
      web | windows | electron)
        check_version "Node.js" "node"
        check_version "npm" "npm"
        ;;
    esac
  done
}

check_android_sdk() {
  if [ -d "$HOME/Library/Android/sdk" ] || [ -n "$ANDROID_HOME" ]; then
    printf "${GREEN}[✔] Android SDK found.${NC}\n"
  else
    printf "${RED}[✘] Android SDK not found.${NC}\n"
    echo "Install instructions for Android Studio? (y/n)"
    read -r sdk
    [[ $sdk == "y" ]] && install_android_studio
  fi
}

# Parse args
while [[ "$#" -gt 0 ]]; do
  case $1 in
    --help) usage ;;
    --dry-run) DRY_RUN=true ;;
    --project)
      shift
      if [ -z "$1" ]; then
        echo "Error: --project requires a path argument."
        exit 1
      fi
      PROJECT_PATH=$1
      ;;
    *) echo "Unknown argument: $1"; usage ;;
  esac
  shift
done

echo "🔍 Checking ReNative development environment..."

# Standard checks
check_version "Node.js" "node"
check_version "npm" "npm"
check_version "Java (JDK)" "java"
check_version "Watchman" "watchman"
check_version "Python3" "python3"

# Xcode CLI
if ! xcode-select -p >/dev/null 2>&1; then
  printf "${RED}[✘] Xcode CLI tools not found.${NC}\n"
  echo "Install Xcode CLI tools? (y/n)"
  read -r xc
  [[ $xc == "y" ]] && install_xcode_cli
else
  printf "${GREEN}[✔] Xcode CLI tools installed.${NC}\n"
fi

# Android SDK
check_android_sdk

# Optional project-specific check
if [ -n "$PROJECT_PATH" ]; then
  check_project_env "$PROJECT_PATH"
fi

echo -e "\n✅ ${GREEN}Environment check complete.${NC}"
