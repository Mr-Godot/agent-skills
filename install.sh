#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
HARNESS="auto"
MODE="symlink"
DRY_RUN=0
UNINSTALL=0

usage() {
  cat <<'EOF'
Install or uninstall herdr-operator (SKILL.md, LESSONS.md, and bin/herdr-operator).

Usage:
  ./install.sh [options]

Options:
  --harness <name>   Target skill directory: auto (default), claude, codex, gemini, agents, all
  --bin-dir <path>   Directory for the herdr-operator CLI (default: ~/.local/bin)
  --copy             Copy files instead of symlinking
  --dry-run          Print actions without modifying the filesystem
  --uninstall        Remove installed skill links/files and CLI link
  -h, --help         Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --harness)
      HARNESS="${2:-}"
      shift 2
      ;;
    --bin-dir)
      BIN_DIR="${2:-}"
      shift 2
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

declare -a TARGETS=()
add_if_parent_exists() {
  local parent="$1"
  local target="$2"
  if [[ -d "$parent" ]]; then
    TARGETS+=("$target")
  fi
}

case "$HARNESS" in
  claude) TARGETS=("${HOME}/.claude/skills/operator") ;;
  codex)  TARGETS=("${HOME}/.codex/skills/operator") ;;
  gemini) TARGETS=("${HOME}/.gemini/config/skills/operator") ;;
  agents) TARGETS=("${HOME}/.agents/skills/operator") ;;
  all)
    TARGETS=(
      "${HOME}/.claude/skills/operator"
      "${HOME}/.codex/skills/operator"
      "${HOME}/.gemini/config/skills/operator"
      "${HOME}/.agents/skills/operator"
    )
    ;;
  auto)
    add_if_parent_exists "${HOME}/.claude" "${HOME}/.claude/skills/operator"
    add_if_parent_exists "${HOME}/.codex" "${HOME}/.codex/skills/operator"
    add_if_parent_exists "${HOME}/.gemini" "${HOME}/.gemini/config/skills/operator"
    add_if_parent_exists "${HOME}/.agents" "${HOME}/.agents/skills/operator"
    if [[ ${#TARGETS[@]} -eq 0 ]]; then
      TARGETS=("${HOME}/.agents/skills/operator")
    fi
    ;;
  *)
    echo "Unsupported --harness value: ${HARNESS}" >&2
    exit 2
    ;;
esac

CLI_TARGET="${BIN_DIR}/herdr-operator"

if [[ "$UNINSTALL" -eq 1 ]]; then
  for target in "${TARGETS[@]}"; do
    if [[ -L "$target" ]]; then
      run_cmd rm "$target"
      echo "Removed symlink: ${target}"
    elif [[ -d "$target" ]]; then
      for f in SKILL.md LESSONS.md; do
        if [[ -e "${target}/${f}" || -L "${target}/${f}" ]]; then
          run_cmd rm "${target}/${f}"
        fi
      done
      echo "Removed installed skill files from: ${target}"
    fi
  done
  if [[ -L "$CLI_TARGET" || -f "$CLI_TARGET" ]]; then
    run_cmd rm "$CLI_TARGET"
    echo "Removed CLI: ${CLI_TARGET}"
  fi
  exit 0
fi

for target in "${TARGETS[@]}"; do
  run_cmd mkdir -p "$target"
  for file in SKILL.md LESSONS.md; do
    if [[ "$MODE" == "copy" ]]; then
      run_cmd cp "${REPO_DIR}/${file}" "${target}/${file}"
    else
      run_cmd ln -sfn "${REPO_DIR}/${file}" "${target}/${file}"
    fi
  done
  echo "Installed skill (${MODE}) -> ${target}"
done

run_cmd mkdir -p "$BIN_DIR"
run_cmd chmod +x "${REPO_DIR}/bin/herdr-operator"
if [[ "$MODE" == "copy" ]]; then
  run_cmd cp "${REPO_DIR}/bin/herdr-operator" "$CLI_TARGET"
  run_cmd chmod +x "$CLI_TARGET"
else
  run_cmd ln -sfn "${REPO_DIR}/bin/herdr-operator" "$CLI_TARGET"
fi
echo "Installed CLI (${MODE}) -> ${CLI_TARGET}"

if [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
  echo "Note: ${BIN_DIR} is not on your PATH. Add: export PATH=\"${BIN_DIR}:\$PATH\""
fi
