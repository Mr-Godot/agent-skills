#!/usr/bin/env bash
# Backup an existing local binary/app bundle and verify build vs installed SHA-256 + signing status.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  verify-install.sh hash <path>
  verify-install.sh backup <existing-path> <backup-dest>
  verify-install.sh compare <built-path> <installed-path>
EOF
}

sha256_path() {
  local target="$1"
  if [[ -f "$target" ]]; then
    if command -v shasum >/dev/null 2>&1; then
      shasum -a 256 "$target" | awk '{print $1}'
    else
      sha256sum "$target" | awk '{print $1}'
    fi
  elif [[ -d "$target" ]]; then
    # Deterministic tree hash for .app bundles or directories
    (
      cd "$target"
      find . -type f | LC_ALL=C sort | while IFS= read -r rel; do
        if command -v shasum >/dev/null 2>&1; then
          shasum -a 256 "$rel"
        else
          sha256sum "$rel"
        fi
      done
    ) | (command -v shasum >/dev/null 2>&1 && shasum -a 256 || sha256sum) | awk '{print $1}'
  else
    echo "error: path not found: $target" >&2
    exit 2
  fi
}

cmd="${1:-}"
case "$cmd" in
  hash)
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    echo "$(sha256_path "$2")  $2"
    ;;
  backup)
    [[ $# -eq 3 ]] || { usage >&2; exit 2; }
    src="$2"
    dst="$3"
    if [[ -e "$dst" ]]; then
      echo "error: backup destination already exists: $dst" >&2
      exit 1
    fi
    mkdir -p "$(dirname "$dst")"
    cp -Rp "$src" "$dst"
    h_src="$(sha256_path "$src")"
    h_dst="$(sha256_path "$dst")"
    if [[ "$h_src" != "$h_dst" ]]; then
      echo "FAIL: backup hash mismatch ($h_src != $h_dst)" >&2
      exit 1
    fi
    echo "OK backup verified: $dst (sha256: $h_dst)"
    ;;
  compare)
    [[ $# -eq 3 ]] || { usage >&2; exit 2; }
    built="$2"
    installed="$3"
    h_built="$(sha256_path "$built")"
    h_inst="$(sha256_path "$installed")"
    echo "Built SHA-256:     $h_built"
    echo "Installed SHA-256: $h_inst"
    if [[ "$h_built" != "$h_inst" ]]; then
      echo "FAIL: build and installed hashes differ." >&2
      exit 1
    fi
    echo "OK hashes match."
    if [[ "$(uname -s)" == "Darwin" ]] && command -v codesign >/dev/null 2>&1; then
      echo "--- macOS codesign ---"
      codesign -dvv "$installed" 2>&1 | grep -E "Executable=|Identifier=|Signature=|Authority=|TeamIdentifier=" || true
    fi
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
