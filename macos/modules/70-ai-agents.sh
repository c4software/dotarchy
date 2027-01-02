#!/usr/bin/env bash
# Agents IA : Claude Code, Codex, opencode, pi, omp.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  need_brew mise

  brew install --cask claude-code codex
  brew install opencode
  mise use -g pi@latest oh-my-pi@latest
}

check() {
  has_cask claude-code codex
  has_brew opencode
  has_mise pi oh-my-pi
}

run "$@"
