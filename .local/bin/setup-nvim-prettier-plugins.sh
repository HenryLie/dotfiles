#!/bin/zsh
set -euo pipefail

export PATH="$HOME/.local/share/mise/shims:$HOME/Library/pnpm:/opt/homebrew/bin:/usr/local/bin:$PATH"

PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/prettier-plugins"
mkdir -p "$PLUGIN_DIR"
cd "$PLUGIN_DIR"

if [ ! -f package.json ]; then
  cat > package.json <<'EOF'
{
  "name": "nvim-prettier-plugins",
  "private": true,
  "dependencies": {
    "prettier": "3.10.3",
    "prettier-plugin-slidev": "1.0.5",
    "prettier-plugin-slidev-vue": "0.2.5"
  }
}
EOF
fi

if command -v pnpm >/dev/null 2>&1; then
  if [ -f pnpm-lock.yaml ]; then
    pnpm install --frozen-lockfile
  else
    pnpm install
  fi
elif command -v npm >/dev/null 2>&1; then
  npm install
else
  echo "setup-nvim-prettier-plugins: pnpm/npm not found in PATH" >&2
  exit 1
fi

if [ ! -f node_modules/prettier-plugin-slidev/dist/index.js ]; then
  echo "setup-nvim-prettier-plugins: prettier-plugin-slidev was not installed" >&2
  exit 1
fi
