#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd -P)

HARNESSES=(
  codex
  antigravity
  qodercn
  qoder
  claude
  opencode
  pi
  kimi-code
  zcode
)

usage() {
  echo "Usage: $0 <install|uninstall> [all|codex|antigravity|qodercn|qoder|claude|opencode|pi|kimi-code|zcode]..." >&2
}

is_supported_harness() {
  local candidate=$1 h
  for h in "${HARNESSES[@]}"; do
    if [ "$h" = "$candidate" ]; then
      return 0
    fi
  done
  return 1
}

harness_base_dir() {
  case "$1" in
  codex) printf '%s\n' "${CODEX_HOME:-$HOME/.codex}" ;;
  antigravity) printf '%s\n' "${ANTIGRAVITY_HOME:-${GEMINI_HOME:-$HOME/.gemini}/config}" ;;
  qodercn) printf '%s\n' "${QODERCN_CONFIG_DIR:-${QODERCN_HOME:-$HOME/.qodercn}}" ;;
  qoder) printf '%s\n' "${QODER_CONFIG_DIR:-${QODER_HOME:-$HOME/.qoder}}" ;;
  claude) printf '%s\n' "${CLAUDE_HOME:-$HOME/.claude}" ;;
  opencode) printf '%s\n' "${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}" ;;
  pi) printf '%s\n' "${PI_CODING_AGENT_DIR:-${PI_HOME:-$HOME/.pi/agent}}" ;;
  kimi-code) printf '%s\n' "${KIMI_HOME:-$HOME/.kimi}" ;;
  zcode) printf '%s\n' "${ZCODE_HOME:-$HOME/.zcode}" ;;
  *) return 1 ;;
  esac
}

harness_agent_ext() {
  case "$1" in
  codex) printf '%s\n' "toml" ;;
  *) printf '%s\n' "md" ;;
  esac
}

skill_dirs() {
  find "$repo_root/skills" -mindepth 2 -maxdepth 3 -type f -name SKILL.md -print0 |
    while IFS= read -r -d '' skill_file; do
      dirname "$skill_file"
    done | LC_ALL=C sort
}

link_skill() {
  local src=$1 dst_root=$2
  local name dst current
  name=$(basename "$src")
  dst=$dst_root/$name

  if [ -L "$dst" ] || [ -e "$dst" ]; then
    if current=$(readlink "$dst" 2>/dev/null) && [ "$current" = "$src" ]; then
      echo "unchanged: $name"
      return 0
    fi
    rm -rf "$dst"
  fi

  ln -s "$src" "$dst"
  echo "$name"
}

install_subagents() {
  local harness=$1 src_root=$2 dst_root=$3 ext=$4
  [ -d "$src_root" ] || return 0

  local subagent name dst current
  while IFS= read -r -d '' subagent; do
    mkdir -p "$dst_root"
    name=$(basename "$subagent")
    dst=$dst_root/$name
    if [ -L "$dst" ] || [ -e "$dst" ]; then
      if current=$(readlink "$dst" 2>/dev/null) && [ "$current" = "$subagent" ]; then
        echo "$harness subagent: unchanged: $name"
        continue
      fi
      rm -rf "$dst"
    fi
    ln -s "$subagent" "$dst"
    echo "$harness subagent: $name"
  done < <(find "$src_root" -maxdepth 1 -type f -name "*.$ext" -print0)
}

install_harness() {
  local harness=$1
  local base_dir skills_root agents_root ext src
  base_dir=$(harness_base_dir "$harness")
  skills_root=$base_dir/skills
  agents_root=$base_dir/agents
  ext=$(harness_agent_ext "$harness")

  mkdir -p "$skills_root"
  while IFS= read -r src; do
    [ -n "$src" ] || continue
    echo "$harness: $(link_skill "$src" "$skills_root")"
    install_subagents "$harness" "$src/agents" "$agents_root" "$ext"
  done < <(skill_dirs)
}

remove_if_exists() {
  local path=$1
  if [ -e "$path" ] || [ -L "$path" ]; then
    rm -rf "$path"
    echo "removed: $path"
  fi
}

uninstall_harness() {
  local harness=$1
  local base_dir skills_root agents_root ext src skill_name subagent
  base_dir=$(harness_base_dir "$harness")
  skills_root=$base_dir/skills
  agents_root=$base_dir/agents
  ext=$(harness_agent_ext "$harness")

  while IFS= read -r src; do
    [ -n "$src" ] || continue
    skill_name=$(basename "$src")
    remove_if_exists "$skills_root/$skill_name"

    if [ -d "$src/agents" ]; then
      while IFS= read -r -d '' subagent; do
        remove_if_exists "$agents_root/$(basename "$subagent")"
      done < <(find "$src/agents" -maxdepth 1 -type f -name "*.$ext" -print0)
    fi
  done < <(skill_dirs)
}

resolve_targets() {
  local seen=" " arg h
  for arg in "$@"; do
    if [ "$arg" = "all" ]; then
      for h in "${HARNESSES[@]}"; do
        case "$seen" in
        *" $h "*) ;;
        *)
          seen="$seen$h "
          printf '%s\n' "$h"
          ;;
        esac
      done
    else
      case "$seen" in
      *" $arg "*) ;;
      *)
        seen="$seen$arg "
        printf '%s\n' "$arg"
        ;;
      esac
    fi
  done
}

if [ $# -eq 0 ]; then
  usage
  exit 1
fi

action=$1
shift

case "$action" in
-h | --help | help)
  usage
  exit 0
  ;;
install | uninstall) ;;
*)
  echo "Unknown command: $action" >&2
  usage
  exit 1
  ;;
esac

if [ $# -eq 0 ]; then
  set -- all
fi

for arg in "$@"; do
  case "$arg" in
  -h | --help)
    usage
    exit 0
    ;;
  all) ;;
  *)
    if ! is_supported_harness "$arg"; then
      echo "Unsupported harness: $arg" >&2
      usage
      exit 1
    fi
    ;;
  esac
done

while IFS= read -r target; do
  [ -n "$target" ] || continue
  case "$action" in
  install) install_harness "$target" ;;
  uninstall) uninstall_harness "$target" ;;
  esac
done < <(resolve_targets "$@")
