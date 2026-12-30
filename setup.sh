#!/bin/bash
# This script is used to create devcontainers.
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | sh
fi

mise exec chezmoi@latest -- chezmoi init --apply https://github.com/justintimejlew/dotfiles.git
