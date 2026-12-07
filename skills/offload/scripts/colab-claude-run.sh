#!/usr/bin/env bash
# Launch a headless Claude Code job inside a fresh Google Colab VM,
# pull back git bundle + format-patch tarball + report, and ALWAYS shut down the VM on exit.
# Wrapped in main() so bash parses the entire file upfront.
main() {
  set -euo pipefail

  if [ "$#" -lt 4 ]; then
    echo "Usage: $0 <session-name> <repo-dir> <brief-file> <output-dir> [--ref <local>:<remote>]... [--gpu T4|L4] [--std-mem] [--model opus] [--effort high] [--timeout 7200] [--dry-run]" >&2
    exit 2
  fi

  SESSION="$1"
  local REPO_DIR
  REPO_DIR="$(cd "$2" && pwd)"
  local BRIEF_FILE
  BRIEF_FILE="$(cd "$(dirname "$3")" && pwd)/$(basename "$3")"
  local OUT_DIR="$4"
  shift 4

  if [ ! -f "$BRIEF_FILE" ]; then
    echo "ERROR: Brief file does not exist: $BRIEF_FILE" >&2
    exit 2
  fi

  local REFS=()
  local SHAPE_ARGS=(--high-mem)
  local MODEL="${COLAB_CLAUDE_MODEL:-opus}"
  local EFFORT="${COLAB_CLAUDE_EFFORT:-high}"
  local TIMEOUT="${COLAB_CLAUDE_TIMEOUT:-7200}"
  DRY_RUN=0

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --ref) REFS+=("$2"); shift 2 ;;
      --std-mem) SHAPE_ARGS=(); shift ;;
      --gpu) SHAPE_ARGS=(--gpu "$2"); shift 2 ;;
      --model) MODEL="$2"; shift 2 ;;
      --effort) EFFORT="$2"; shift 2 ;;
      --timeout) TIMEOUT="$2"; shift 2 ;;
      --dry-run) DRY_RUN=1; shift ;;
      *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
  done

  # Confidentiality guard (colon-separated OFFLOAD_DENY_PATTERNS + .offloadignore marker)
  check_safe_path() {
    local target="$1"
    if [ -f "$target/.no-offload" ]; then
      echo "REFUSED: $target contains a .no-offload marker file." >&2
      exit 3
    fi
    if [ -n "${OFFLOAD_DENY_PATTERNS:-}" ]; then
      local IFS=':'
      local pat
      for pat in $OFFLOAD_DENY_PATTERNS; do
        [ -z "$pat" ] && continue
        case "$target" in
          *"$pat"*)
            echo "REFUSED: $target matched OFFLOAD_DENY_PATTERNS ($pat)." >&2
            exit 3
            ;;
        esac
      done
    fi
  }
  check_safe_path "$REPO_DIR"
  local r
  for r in "${REFS[@]}"; do
    check_safe_path "${r%%:*}"
  done

  local TOKEN_FILE="${CLAUDE_OAUTH_TOKEN_FILE:-$HOME/.config/claude-code/oauth-token}"
  if [ "$DRY_RUN" -eq 0 ] && [ ! -s "$TOKEN_FILE" ]; then
    echo "ERROR: Missing Claude OAuth token at $TOKEN_FILE." >&2
    exit 1
  fi

  local GIT_NAME GIT_EMAIL
  GIT_NAME="${OFFLOAD_GIT_NAME:-$(git -C "$REPO_DIR" config user.name 2>/dev/null || git config --global user.name 2>/dev/null || echo 'Offload Worker')}"
  GIT_EMAIL="${OFFLOAD_GIT_EMAIL:-$(git -C "$REPO_DIR" config user.email 2>/dev/null || git config --global user.email 2>/dev/null || echo 'offload@localhost')}"

  AUTH_MODE="${COLAB_AUTH_MODE:-oauth2}"
  local STAGE_PARENT="${OFFLOAD_TMP_DIR:-${TMPDIR:-/tmp}}"
  mkdir -p "$OUT_DIR" "$STAGE_PARENT"
  TMP_STAGE="$(mktemp -d "${STAGE_PARENT%/}/colab-${SESSION}-XXXXXX")"

  cleanup() {
    local rc=$?
    if [ "$DRY_RUN" -eq 0 ]; then
      echo "[colab-claude:$SESSION] Stopping Colab VM..."
      colab --auth="$AUTH_MODE" stop -s "$SESSION" >/dev/null 2>&1 || true
    fi
    rm -rf "$TMP_STAGE"
    exit "$rc"
  }
  trap cleanup EXIT INT TERM

  echo "[colab-claude:$SESSION] Packing $REPO_DIR"
  local IS_SHALLOW="false" REPO_MODE PACK_FILE BASE_BRANCH
  if [ -d "$REPO_DIR/.git" ]; then
    IS_SHALLOW="$(git -C "$REPO_DIR" rev-parse --is-shallow-repository 2>/dev/null || echo false)"
  fi
  if [ -d "$REPO_DIR/.git" ] && [ "$IS_SHALLOW" != "true" ]; then
    git -C "$REPO_DIR" bundle create "$TMP_STAGE/repo.bundle" --all >/dev/null
    REPO_MODE="bundle"
    PACK_FILE="$TMP_STAGE/repo.bundle"
    BASE_BRANCH="$(git -C "$REPO_DIR" rev-parse --abbrev-ref HEAD)"
  else
    COPYFILE_DISABLE=1 tar \
      --exclude=node_modules --exclude=.git --exclude=dist --exclude=.wrangler \
      --exclude=.venv --exclude=target --exclude=.playwright-mcp --exclude=.next \
      --exclude=.astro --exclude=.vercel --exclude=coverage \
      --exclude='.env' --exclude='.env.*' --exclude='*.pem' --exclude='*.key' \
      --exclude='id_rsa' --exclude='id_ed25519' \
      -czf "$TMP_STAGE/repo.tar.gz" -C "$REPO_DIR" .
    REPO_MODE="tar"
    PACK_FILE="$TMP_STAGE/repo.tar.gz"
    BASE_BRANCH="$(git -C "$REPO_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    local pack_size
    pack_size="$(wc -c < "$PACK_FILE" | tr -d ' ')"
    echo "[dry-run] session=$SESSION mode=$REPO_MODE branch=$BASE_BRANCH model=$MODEL effort=$EFFORT timeout=$TIMEOUT bytes=$pack_size"
    echo "[dry-run] confidentiality guard passed; no VM provisioned."
    return 0
  fi

  colab_upload() {
    local src="$1" dst="$2" attempt=1
    while [ "$attempt" -le 4 ]; do
      if colab --auth="$AUTH_MODE" upload -s "$SESSION" "$src" "$dst"; then
        return 0
      fi
      echo "[colab-claude:$SESSION] upload attempt $attempt failed, retrying in 4s..." >&2
      sleep 4
      attempt=$((attempt + 1))
    done
    return 1
  }

  provision_and_upload() {
    local try_vm=1
    while [ "$try_vm" -le 2 ]; do
      echo "[colab-claude:$SESSION] Provisioning Colab VM (attempt $try_vm, ${SHAPE_ARGS[*]:-standard})"
      if ! colab --auth="$AUTH_MODE" new -s "$SESSION" "${SHAPE_ARGS[@]}"; then
        echo "[colab-claude:$SESSION] Fallback to --gpu T4..." >&2
        sleep 4
        if ! colab --auth="$AUTH_MODE" new -s "$SESSION" --gpu T4; then
          echo "[colab-claude:$SESSION] Fallback to --gpu L4..." >&2
          sleep 4
          colab --auth="$AUTH_MODE" new -s "$SESSION" --gpu L4
        fi
      fi
      sleep 3
      echo "[colab-claude:$SESSION] Uploading repo ($REPO_MODE) and brief"
      if colab_upload "$PACK_FILE" "/content/$(basename "$PACK_FILE")" && colab_upload "$BRIEF_FILE" "/content/brief.md"; then
        return 0
      fi
      echo "[colab-claude:$SESSION] Bad Colab proxy region on attempt $try_vm; recycling VM..." >&2
      colab --auth="$AUTH_MODE" stop -s "$SESSION" >/dev/null 2>&1 || true
      sleep 3
      try_vm=$((try_vm + 1))
    done
    return 1
  }

  provision_and_upload

  if [ "${#REFS[@]}" -gt 0 ]; then
    mkdir -p "$TMP_STAGE/refs"
    for r in "${REFS[@]}"; do
      local src="${r%%:*}" dst="${r#*:}"
      if [ -d "$src" ]; then
        mkdir -p "$TMP_STAGE/refs/$dst"
        rsync -a --exclude=node_modules --exclude=.git --exclude=dist --exclude=target --exclude='.env*' --exclude='*.pem' --exclude='*.key' "$src/" "$TMP_STAGE/refs/$dst/"
      elif [ -f "$src" ]; then
        mkdir -p "$(dirname "$TMP_STAGE/refs/$dst")"
        cp "$src" "$TMP_STAGE/refs/$dst"
      fi
    done
    COPYFILE_DISABLE=1 tar -czf "$TMP_STAGE/refs.tar.gz" -C "$TMP_STAGE/refs" .
    colab_upload "$TMP_STAGE/refs.tar.gz" "/content/refs.tar.gz"
  fi

  {
    printf 'REPO_MODE=%q\n' "$REPO_MODE"
    printf 'BASE_BRANCH=%q\n' "$BASE_BRANCH"
    printf 'MODEL=%q\n' "$MODEL"
    printf 'EFFORT=%q\n' "$EFFORT"
    printf 'GIT_NAME=%q\n' "$GIT_NAME"
    printf 'GIT_EMAIL=%q\n' "$GIT_EMAIL"
  } > "$TMP_STAGE/job.env"
  colab_upload "$TMP_STAGE/job.env" "/content/job.env"

  cat > "$TMP_STAGE/remote_run.sh" <<'REMOTE_EOF'
#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source /content/job.env

TOKEN="$(tr -d '\r\n' < /content/.claude_oauth)"
rm -f /content/.claude_oauth

id -u worker >/dev/null 2>&1 || useradd -m -s /bin/bash worker

mkdir -p /content/work /content/out /content/refs
git config --global --add safe.directory '*'
if [ -f /content/refs.tar.gz ]; then
  tar --no-same-owner -xzf /content/refs.tar.gz -C /content/refs
fi

if ! command -v node >/dev/null 2>&1 || [ "$(node -v | sed 's/v//' | cut -d. -f1)" -lt 20 ]; then
  echo "[remote] Installing Node.js 22..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null 2>&1
  apt-get install -y -qq nodejs >/dev/null 2>&1
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "[remote] Installing @anthropic-ai/claude-code..."
  npm install -g @anthropic-ai/claude-code >/dev/null 2>&1
fi

echo "[remote] Node $(node -v), Claude $(claude --version 2>&1 || true), CPUs=$(nproc), RAM=$(free -h | awk '/Mem:/{print $2}')"

cd /content/work
rm -rf repo
if [ "$REPO_MODE" = "bundle" ]; then
  git clone /content/repo.bundle repo
  cd repo
  git checkout "$BASE_BRANCH" 2>/dev/null || true
else
  mkdir -p repo
  tar --no-same-owner -xzf /content/repo.tar.gz -C repo
  cd repo
  git init -b main
  git config user.name "$GIT_NAME"
  git config user.email "$GIT_EMAIL"
  git add -A
  git commit -m "chore: initial snapshot" >/dev/null
fi

git config user.name "$GIT_NAME"
git config user.email "$GIT_EMAIL"
START_SHA="$(git rev-parse HEAD)"
echo "$START_SHA" > /content/out/start_sha.txt

chown -R worker:worker /content/work /content/out /content/refs /content/brief.md

CLAUDE_BIN="$(command -v claude)"
NODE_DIR="$(dirname "$(command -v node)")"
CLAUDE_DIR="$(dirname "$CLAUDE_BIN")"

install -m 600 -o worker -g worker /dev/null /home/worker/.oauth_env
{
  printf 'export CLAUDE_CODE_OAUTH_TOKEN=%q\n' "$TOKEN"
  printf 'export PATH=%q:"$PATH"\n' "$CLAUDE_DIR:$NODE_DIR"
  printf 'export OFFLOAD_CLAUDE_BIN=%q\n' "$CLAUDE_BIN"
  printf 'export OFFLOAD_MODEL=%q\n' "$MODEL"
  printf 'export OFFLOAD_EFFORT=%q\n' "$EFFORT"
  printf 'export OFFLOAD_GIT_NAME=%q\n' "$GIT_NAME"
  printf 'export OFFLOAD_GIT_EMAIL=%q\n' "$GIT_EMAIL"
} > /home/worker/.oauth_env
unset TOKEN

su - worker -c '
set -euo pipefail
source /home/worker/.oauth_env
rm -f /home/worker/.oauth_env
cd /content/work/repo
git config --global user.name "$OFFLOAD_GIT_NAME"
git config --global user.email "$OFFLOAD_GIT_EMAIL"
git config --global --add safe.directory /content/work/repo
PROMPT="Read and execute /content/brief.md inside /content/work/repo. Reference files (if any) are in /content/refs/. Do not read host paths outside /content/work/repo or /content/refs/. Run all required tests and builds, commit cleanly on a local git branch (do NOT push or deploy), and write a concise summary report to /content/out/report.md."
"$OFFLOAD_CLAUDE_BIN" -p "$PROMPT" \
  --model "$OFFLOAD_MODEL" \
  --effort "$OFFLOAD_EFFORT" \
  --permission-mode auto \
  --output-format text \
  > /content/out/claude_stdout.txt 2> /content/out/claude_stderr.txt
' || echo "[remote] claude exited non-zero ($?)"

cd /content/work/repo
END_SHA="$(git rev-parse HEAD)"
git rev-parse --abbrev-ref HEAD > /content/out/branch.txt
git status --short > /content/out/git_status.txt
git log "${START_SHA}..HEAD" --oneline > /content/out/commits.txt || true
if [ "$START_SHA" != "$END_SHA" ]; then
  git bundle create /content/out/result.bundle "${START_SHA}..HEAD"
  mkdir -p /content/out/patches_dir
  git format-patch --binary -o /content/out/patches_dir "${START_SHA}..HEAD" >/dev/null
  tar -czf /content/out/patches.tar.gz -C /content/out/patches_dir .
fi
git diff > /content/out/uncommitted.patch || true
echo "$END_SHA" > /content/out/end_sha.txt
echo "[remote] Finished. START=$START_SHA END=$END_SHA BRANCH=$(cat /content/out/branch.txt)"
REMOTE_EOF

  colab_upload "$TMP_STAGE/remote_run.sh" "/content/remote_run.sh"
  colab_upload "$TOKEN_FILE" "/content/.claude_oauth"

  cat > "$TMP_STAGE/invoke.py" <<'PY_EOF'
import subprocess, threading, time
subprocess.run(["chmod", "600", "/content/.claude_oauth"], check=True)
subprocess.run(["chmod", "+x", "/content/remote_run.sh"], check=True)
p = subprocess.Popen(
    ["/bin/bash", "/content/remote_run.sh"],
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
    bufsize=1,
)
done = threading.Event()
t0 = time.monotonic()
def heartbeat():
    while not done.wait(15):
        elapsed = int(time.monotonic() - t0)
        print(f"[heartbeat] running {elapsed}s...", flush=True)
hb = threading.Thread(target=heartbeat, daemon=True)
hb.start()
log_lines = []
for line in p.stdout:
    print(line, end="", flush=True)
    log_lines.append(line)
rc = p.wait()
done.set()
with open("/content/out/runner.log", "w") as fh:
    fh.writelines(log_lines)
print(f"[invoke] exit={rc}", flush=True)
if rc != 0:
    raise RuntimeError(f"remote_run.sh exited with {rc}")
PY_EOF

  echo "[colab-claude:$SESSION] Executing Claude Code ($MODEL/$EFFORT, timeout ${TIMEOUT}s) on Colab VM..."
  colab --auth="$AUTH_MODE" exec -s "$SESSION" --timeout "$TIMEOUT" -f "$TMP_STAGE/invoke.py"

  echo "[colab-claude:$SESSION] Downloading outputs to $OUT_DIR"
  local f
  for f in runner.log report.md claude_stdout.txt claude_stderr.txt commits.txt git_status.txt branch.txt start_sha.txt end_sha.txt result.bundle patches.tar.gz uncommitted.patch; do
    colab --auth="$AUTH_MODE" download -s "$SESSION" "/content/out/$f" "$OUT_DIR/$f" >/dev/null 2>&1 || true
  done

  echo "[colab-claude:$SESSION] Complete. Files in $OUT_DIR:"
  ls -la "$OUT_DIR"
}
main "$@"
