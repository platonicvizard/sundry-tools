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


Install Globally
You can symlink the CLI to use it system-wide:
```
ln -s $(pwd)/renative-env-tools.sh /usr/local/bin/renv-tools
```