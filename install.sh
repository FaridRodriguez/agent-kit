#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

link_path() {
  local source="$1"
  local target="$2"
  local target_parent

  if [[ ! -e "$source" ]]; then
    return 0
  fi

  target_parent="$(dirname -- "$target")"
  mkdir -p -- "$target_parent"

  if [[ -L "$target" ]]; then
    if [[ "$(readlink -- "$target" 2>/dev/null || true)" == "$source" ]]; then
      printf 'Already linked: %s\n' "$target"
      return 0
    fi
    rm -- "$target"
  elif [[ -e "$target" ]]; then
    printf 'Skipping existing non-symlink: %s\n' "$target" >&2
    return 0
  fi

  ln -s -- "$source" "$target"
  printf 'Linked %s -> %s\n' "$target" "$source"
}

for assistant_home in "$HOME/.claude" "$HOME/.gemini"; do
  link_path "$ROOT_DIR/skills" "$assistant_home/skills"
  link_path "$ROOT_DIR/agents" "$assistant_home/agents"
  link_path "$ROOT_DIR/prompts" "$assistant_home/commands"
done

link_path "$ROOT_DIR/providers/claude/hooks" "$HOME/.claude/hooks"
link_path "$ROOT_DIR/providers/claude/settings.json" "$HOME/.claude/settings.json"
link_path "$ROOT_DIR/providers/gemini/settings.json" "$HOME/.gemini/settings.json"
