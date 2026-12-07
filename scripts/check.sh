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

echo "3. Running unit tests across all skills..."
for test_dir in skills/*/tests; do
  [[ -d "$test_dir" ]] || continue
  echo "  Testing ${test_dir}..."
  python3 -m unittest discover -s "$test_dir" -v
done

echo "4. Checking shell script syntax..."
bash -n install.sh
bash -n scripts/check.sh

echo "All checks passed."
