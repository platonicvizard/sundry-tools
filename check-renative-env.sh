#!/bin/bash

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Flags
DRY_RUN=false

# Usage guide
usage() {
  echo -e "${YELLOW}ReNative Environment Checker${NC}"
  echo "Usage: ./check-renative-env.sh [--dry-run] [--help]"
  echo ""
  echo "Options:"
  echo "  --dry-run    Show the steps that would be executed, but do not execute them"
  echo "  --help       Show this help message"
  exit 0
}

# Parse arguments
for arg in "$@"; do
  case $arg in
    --help)
      usage
      ;;
    --dry-run)
      DRY_RUN=true
      ;;
    *)
      echo "Unknown option: $arg"
      usage
      ;;
  esac
done

# Dry-run wrapper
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
  maybe_exec 'export NVM_DIR="$HOME/.nvm"'
  maybe_exec '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"'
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

# Version checks
check_version() {
  local name=$1
  local cmd=$2

  if command -v "$cmd" >/dev/null 2>&1; then
    local version=$($cmd --version 2>&1 | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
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

# Main check
echo "🔍 Checking ReNative development environment..."

check_version "node" "node"
check_version "npm" "npm"
check_version "java" "java"
check_version "watchman" "watchman"
check_version "python3" "python3"

if ! xcode-select -p >/dev/null 2>&1; then
  printf "${RED}[✘] Xcode CLI tools not found.${NC}\n"
  echo "Install Xcode CLI tools? (y/n)"
  read -r xc
  [[ $xc == "y" ]] && install_xcode_cli
else
  printf "${GREEN}[✔] Xcode CLI tools installed.${NC}\n"
fi

if [ -d "$HOME/Library/Android/sdk" ] || [ -n "$ANDROID_HOME" ]; then
  printf "${GREEN}[✔] Android SDK found.${NC}\n"
else
  printf "${RED}[✘] Android SDK not found.${NC}\n"
  echo "Install instructions for Android Studio? (y/n)"
  read -r sdk
  [[ $sdk == "y" ]] && install_android_studio
fi

echo -e "\n✅ ${GREEN}Environment check complete.${NC}"
