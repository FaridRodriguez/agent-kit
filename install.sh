#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# Symlink $target -> $source. Replaces an existing symlink, but never touches
# a real file or directory.
link_path() {
  local source="$1"
  local target="$2"

  if [[ ! -e "$source" ]]; then
    return 0
  fi

  mkdir -p -- "$(dirname -- "$target")"

  if [[ -L "$target" ]]; then
    if [[ "$(readlink -- "$target")" == "$source" ]]; then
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

# Link each skill directory individually into $skills_dir, so skills managed
# elsewhere (e.g. Claude's synced/ folder) can live alongside ours.
link_skills() {
  local skills_dir="$1"
  local skill_path link

  # Older installs linked the whole directory to the repo; convert it to a
  # real directory, otherwise per-skill links would be created inside the repo.
  if [[ -L "$skills_dir" && "$(readlink -- "$skills_dir")" == "$ROOT_DIR/skills" ]]; then
    rm -- "$skills_dir"
    printf 'Removed whole-directory link: %s\n' "$skills_dir"
  fi
  mkdir -p -- "$skills_dir"

  # Remove links to skills that no longer exist in the repo.
  for link in "$skills_dir"/*; do
    if [[ -L "$link" && "$(readlink -- "$link")" == "$ROOT_DIR/skills/"* && ! -e "$link" ]]; then
      rm -- "$link"
      printf 'Removed stale link: %s\n' "$link"
    fi
  done

  for skill_path in "$ROOT_DIR"/skills/*/; do
    skill_path="${skill_path%/}"
    [[ -f "$skill_path/SKILL.md" ]] || continue
    link_path "$skill_path" "$skills_dir/$(basename -- "$skill_path")"
  done
}

install_shared() {
  local assistant_home="$1"
  link_skills "$assistant_home/skills"
  link_path "$ROOT_DIR/agents" "$assistant_home/agents"
  link_path "$ROOT_DIR/prompts" "$assistant_home/commands"
}

install_claude() {
  install_shared "$HOME/.claude"
  link_path "$ROOT_DIR/providers/claude/hooks" "$HOME/.claude/hooks"
  link_path "$ROOT_DIR/providers/claude/settings.json" "$HOME/.claude/settings.json"
}

install_gemini() {
  install_shared "$HOME/.gemini"
  link_path "$ROOT_DIR/providers/gemini/settings.json" "$HOME/.gemini/settings.json"
}

ALL_PROVIDERS=(claude gemini)

usage() {
  cat <<EOF
Usage: $(basename -- "$0") [provider...]

Link this kit's skills, agents and prompts into each provider's home.
With no provider, installs into all of them.

Providers: ${ALL_PROVIDERS[*]}

Examples:
  $(basename -- "$0")           # all providers
  $(basename -- "$0") claude    # only ~/.claude
EOF
}

providers=()
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    claude|gemini) providers+=("$arg") ;;
    *) printf 'Unknown provider: %s\n\n' "$arg" >&2; usage >&2; exit 1 ;;
  esac
done
if [[ ${#providers[@]} -eq 0 ]]; then
  providers=("${ALL_PROVIDERS[@]}")
fi

for provider in "${providers[@]}"; do
  printf '== %s\n' "$provider"
  "install_$provider"
done
