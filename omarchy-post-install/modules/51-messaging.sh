#!/usr/bin/env bash
# Messageries : Slack, Telegram, Signal.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

pkgs=(slack-desktop telegram-desktop signal-desktop)

setup() {
  omarchy-pkg-add "${pkgs[@]}"
}

check() {
  has_pkg "${pkgs[@]}"
}

run "$@"
