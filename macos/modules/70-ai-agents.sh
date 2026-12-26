#!/usr/bin/env bash
# Agents IA : Claude Code, Codex, opencode, pi, omp, et leur configuration llm-proxy.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
need_brew mise gum jq

brew install --cask claude-code codex
brew install opencode
mise use -g pi@latest oh-my-pi@latest

omarchy="$MACOS_DIR/../omarchy-post-install"
cp "$omarchy/bin/llm-proxy-key" "$omarchy/bin/opencode-sync-model" ~/.local/bin/

# Provider, MCP et clé de compte : le module d'Omarchy, qui n'a rien de propre
# à Linux
SCRIPT_DIR="$omarchy" bash "$omarchy/modules/70-ai-agents.sh"
