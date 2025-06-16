# ReNative Environment Checker

This CLI tool verifies and optionally repairs your ReNative environment, including:

- Node.js, npm
- Java (JDK), Watchman, Python3
- Android SDK
- Xcode CLI tools
- Project-specific requirements

---

## 🔧 Features

| Feature                  | Description                                                                 |
|--------------------------|-----------------------------------------------------------------------------|
| `--dry-run`              | Show all actions without executing anything                                 |
| `--project <path>`       | Analyze a ReNative project and check required platform environments         |
| 🔄 Auto-fix support       | Prompts to install or fix missing tools with safe commands                  |
| 📝 JSON reporting        | Saves the output as `renative-env-report.json` for easy CI tracking         |
| 📋 Manual Fix Guidance    | If you decline auto-fix, manual instructions are shown                      |

---

## 🔄 Example Usage

### Full check and auto-fix:

```bash
./check-renative-env.sh


## ✨ Add Your Own Environment Check

Use the helper script to scaffold a new check:

```bash
./generate-feature.sh <tool-name>


# ✅ ReNative Environment Feature Checks

This document is automatically generated from `features/features.json`. It lists all environment features being validated and auto-fixable by the `check-renative-env.sh` CLI.

| Feature Key | Display Name | Command | Auto Fix Command |
|-------------|--------------|---------|------------------|
| `docker` | Docker | `docker` | `brew install --cask docker` |
| `git` | Git | `git` | `brew install git` |
| `jq` | Jq | `jq` | `brew install jq` |
