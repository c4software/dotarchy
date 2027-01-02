#!/usr/bin/env bash
# Agents IA : Claude Code, Codex, opencode, pi, omp, et leur configuration llm-proxy.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

omarchy="$MACOS_DIR/../omarchy-post-install"

setup() {
  need_brew mise gum jq

  brew install --cask claude-code codex
  brew install opencode
  mise use -g pi@latest oh-my-pi@latest

  cp "$omarchy/bin/llm-proxy-key" "$omarchy/bin/opencode-sync-model" ~/.local/bin/

  # Provider, MCP et clé de compte : le module d'Omarchy, qui n'a rien de propre
  # à Linux
  bash "$omarchy/modules/70-ai-agents.sh"
}

check() {
  has_cask claude-code codex
  has_brew opencode
  has_mise pi oh-my-pi
  for f in llm-proxy-key opencode-sync-model; do same_file "$omarchy/bin/$f" ~/.local/bin/$f; done
  # Affiche lui-même ce qui lui manque
  bash "$omarchy/modules/70-ai-agents.sh" check || todos=$((todos + 1))
}

run "$@"
