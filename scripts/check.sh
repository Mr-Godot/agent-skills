#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "1. Checking SKILL.md frontmatter across all skills..."
python3 - <<'PY'
import pathlib, re, sys

skills = sorted(pathlib.Path("skills").glob("*/SKILL.md"))
if not skills:
    print("FAIL: No skills/*/SKILL.md files found.")
    sys.exit(1)

for skill_md in skills:
    text = skill_md.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        print(f"FAIL: Missing YAML frontmatter in {skill_md}")
        sys.exit(1)
    header = m.group(1)
    if not re.search(r"^name:\s*\S+", header, re.M):
        print(f"FAIL: Missing 'name:' in {skill_md}")
        sys.exit(1)
    if not re.search(r"^description:\s*\S+", header, re.M):
        print(f"FAIL: Missing 'description:' in {skill_md}")
        sys.exit(1)
    print(f"  OK {skill_md}")
PY

echo "2. Validating JSON files across all skills..."
while IFS= read -r json_file; do
  [[ -z "$json_file" ]] && continue
  python3 -m json.tool "$json_file" > /dev/null
  echo "  OK ${json_file}"
done < <(find skills -name "*.json" | sort)

echo "3. Running Python unit tests across all skills..."
for test_dir in skills/*/tests; do
  [[ -d "$test_dir" ]] || continue
  echo "  Testing ${test_dir}..."
  python3 -m unittest discover -s "$test_dir" -v
done

echo "4. Running Node.js tests (if node is available)..."
if command -v node >/dev/null 2>&1; then
  for skill_dir in skills/*; do
    shopt -s nullglob
    cjs_tests=("${skill_dir}"/*.test.cjs)
    shopt -u nullglob
    if [[ ${#cjs_tests[@]} -gt 0 ]]; then
      echo "  Testing ${skill_dir} (${#cjs_tests[@]} Node test file(s))..."
      node --test "${cjs_tests[@]}"
    fi
  done
else
  echo "  Skipping Node.js tests (node not installed)."
fi

echo "5. Checking shell script syntax across repository..."
while IFS= read -r sh_file; do
  [[ -z "$sh_file" ]] && continue
  bash -n "$sh_file"
  echo "  OK ${sh_file}"
done < <(find . -maxdepth 4 -name "*.sh" -not -path "./.git/*" | sort)

echo "All checks passed."
