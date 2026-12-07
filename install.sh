#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_ROOT="${REPO_DIR}/skills"
BIN_DIR="${HOME}/.local/bin"
HARNESS="auto"
MODE="symlink"
DRY_RUN=0
UNINSTALL=0
LIST_ONLY=0
declare -a SELECTED_SKILLS=()

usage() {
  cat <<'EOF'
Install, list, or uninstall skills from Mr-Godot/agent-skills.

Usage:
  ./install.sh [options]

Options:
  --list             List available skills in this repository and exit
  --skill <name>     Install/uninstall a specific skill (repeatable; default: all skills)
  --all              Install/uninstall all skills (default)
  --harness <name>   Target skill directory: auto (default), claude, codex, gemini, agents, all
  --bin-dir <path>   Directory for companion CLIs from skills/*/bin/ (default: ~/.local/bin)
  --copy             Copy files instead of symlinking
  --dry-run          Print actions without modifying the filesystem
  --uninstall        Remove installed skill links/files and companion CLI links
  -h, --help         Show this help
EOF
}

discover_all_skills() {
  local dir
  for dir in "${SKILLS_ROOT}"/*; do
    if [[ -d "$dir" && -f "${dir}/SKILL.md" ]]; then
      basename "$dir"
    fi
  done
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list)
      LIST_ONLY=1
      shift
      ;;
    --skill)
      SELECTED_SKILLS+=("${2:-}")
      shift 2
      ;;
    --all)
      SELECTED_SKILLS=()
      shift
      ;;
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

if [[ "$LIST_ONLY" -eq 1 ]]; then
  echo "Available skills in ${REPO_DIR}:"
  while IFS= read -r skill; do
    [[ -z "$skill" ]] && continue
    echo "- ${skill}"
  done < <(discover_all_skills)
  exit 0
fi

if [[ ${#SELECTED_SKILLS[@]} -eq 0 ]]; then
  while IFS= read -r skill; do
    [[ -z "$skill" ]] && continue
    SELECTED_SKILLS+=("$skill")
  done < <(discover_all_skills)
fi

if [[ ${#SELECTED_SKILLS[@]} -eq 0 ]]; then
  echo "No skills found under ${SKILLS_ROOT}" >&2
  exit 1
fi

for skill in "${SELECTED_SKILLS[@]}"; do
  if [[ ! -f "${SKILLS_ROOT}/${skill}/SKILL.md" ]]; then
    echo "Skill not found: ${skill} (expected ${SKILLS_ROOT}/${skill}/SKILL.md)" >&2
    exit 1
  fi
done

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

declare -a BASE_DIRS=()
add_if_parent_exists() {
  local parent="$1"
  local target="$2"
  if [[ -d "$parent" ]]; then
    BASE_DIRS+=("$target")
  fi
}

case "$HARNESS" in
  claude) BASE_DIRS=("${HOME}/.claude/skills") ;;
  codex)  BASE_DIRS=("${HOME}/.codex/skills") ;;
  gemini) BASE_DIRS=("${HOME}/.gemini/config/skills") ;;
  agents) BASE_DIRS=("${HOME}/.agents/skills") ;;
  all)
    BASE_DIRS=(
      "${HOME}/.claude/skills"
      "${HOME}/.codex/skills"
      "${HOME}/.gemini/config/skills"
      "${HOME}/.agents/skills"
    )
    ;;
  auto)
    add_if_parent_exists "${HOME}/.claude" "${HOME}/.claude/skills"
    add_if_parent_exists "${HOME}/.codex" "${HOME}/.codex/skills"
    add_if_parent_exists "${HOME}/.gemini" "${HOME}/.gemini/config/skills"
    add_if_parent_exists "${HOME}/.agents" "${HOME}/.agents/skills"
    if [[ ${#BASE_DIRS[@]} -eq 0 ]]; then
      BASE_DIRS=("${HOME}/.agents/skills")
    fi
    ;;
  *)
    echo "Unsupported --harness value: ${HARNESS}" >&2
    exit 2
    ;;
esac

install_skill() {
  local skill="$1"
  local src_dir="${SKILLS_ROOT}/${skill}"
  local base target md_file md_name bin_file bin_name cli_target

  for base in "${BASE_DIRS[@]}"; do
    target="${base}/${skill}"
    if [[ "$UNINSTALL" -eq 1 ]]; then
      if [[ -L "$target" ]]; then
        run_cmd rm "$target"
        echo "Removed symlink: ${target}"
      elif [[ -d "$target" ]]; then
        for md_file in "${src_dir}"/*.md; do
          [[ -e "$md_file" ]] || continue
          md_name="$(basename "$md_file")"
          [[ "$md_name" == "README.md" ]] && continue
          if [[ -e "${target}/${md_name}" || -L "${target}/${md_name}" ]]; then
            run_cmd rm "${target}/${md_name}"
          fi
        done
        echo "Removed skill files for '${skill}' from: ${target}"
      fi
    else
      run_cmd mkdir -p "$target"
      for md_file in "${src_dir}"/*.md; do
        [[ -e "$md_file" ]] || continue
        md_name="$(basename "$md_file")"
        [[ "$md_name" == "README.md" ]] && continue
        if [[ "$MODE" == "copy" ]]; then
          run_cmd cp "$md_file" "${target}/${md_name}"
        else
          run_cmd ln -sfn "$md_file" "${target}/${md_name}"
        fi
      done
      echo "Installed skill '${skill}' (${MODE}) -> ${target}"
    fi
  done

  if [[ -d "${src_dir}/bin" ]]; then
    for bin_file in "${src_dir}"/bin/*; do
      [[ -f "$bin_file" ]] || continue
      bin_name="$(basename "$bin_file")"
      cli_target="${BIN_DIR}/${bin_name}"
      if [[ "$UNINSTALL" -eq 1 ]]; then
        if [[ -L "$cli_target" || -f "$cli_target" ]]; then
          run_cmd rm "$cli_target"
          echo "Removed CLI: ${cli_target}"
        fi
      else
        run_cmd mkdir -p "$BIN_DIR"
        run_cmd chmod +x "$bin_file"
        if [[ "$MODE" == "copy" ]]; then
          run_cmd cp "$bin_file" "$cli_target"
          run_cmd chmod +x "$cli_target"
        else
          run_cmd ln -sfn "$bin_file" "$cli_target"
        fi
        echo "Installed CLI '${bin_name}' (${MODE}) -> ${cli_target}"
      fi
    done
  fi
}

for skill in "${SELECTED_SKILLS[@]}"; do
  install_skill "$skill"
done

if [[ "$UNINSTALL" -eq 0 && ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
  echo "Note: ${BIN_DIR} is not on your PATH. Add: export PATH=\"${BIN_DIR}:\$PATH\""
fi
