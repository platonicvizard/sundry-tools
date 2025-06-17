#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

COMMAND=$1
shift

case "$COMMAND" in
  check)
    "$SCRIPT_DIR/bin/check-env.sh" "$@"
    ;;
  add-feature)
    "$SCRIPT_DIR/bin/generate-feature.sh" "$@"
    ;;
  docs)
    "$SCRIPT_DIR/bin/generate-feature-docs.sh"
    ;;
  *)
    echo "ReNative Env Tools CLI"
    echo "Usage:"
    echo "  ./renative-env-tools.sh check                 # Check environment"
    echo "  ./renative-env-tools.sh add-feature <name>    # Add new feature"
    echo "  ./renative-env-tools.sh docs                  # Generate docs"
    exit 1
    ;;
esac
