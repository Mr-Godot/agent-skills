#!/usr/bin/env python3
"""Validate a visual HTML report against the visual-html-report skill gates."""

import argparse
from html.parser import HTMLParser
from pathlib import Path
import re
import sys


class ReportAuditor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_style = False
        self.in_script = False
        self.in_details = 0
        self.in_table = 0
        self.current_table_first_th = None
        self.collecting_th = False
        self.th_buf = []
        self.table_headers = []
        self.list_stack = []
        self.list_counts = []
        self.prose_chunks = []
        self.has_svg_or_canvas = False
        self.has_details = False
        self.has_credit_link = False
        self.external_local_assets = []

    def handle_starttag(self, tag, attrs):
        attr_map = dict(attrs)
        if tag == "style":
            self.in_style = True
        elif tag == "script":
            self.in_script = True
        elif tag == "details":
            self.in_details += 1
            self.has_details = True
        elif tag in ("svg", "canvas"):
            self.has_svg_or_canvas = True
        elif tag == "table":
            self.in_table += 1
            self.current_table_first_th = None
        elif tag == "th" and self.in_table > 0 and self.current_table_first_th is None:
            self.collecting_th = True
            self.th_buf = []
        elif tag in ("ul", "ol"):
            self.list_stack.append({"count": 0, "in_details": self.in_details > 0})
        elif tag == "li" and self.list_stack:
            self.list_stack[-1]["count"] += 1
        elif tag == "a":
            href = (attr_map.get("href") or "").strip().rstrip("/")
            if href.lower() == "https://x.com/mr_godot":
                self.has_credit_link = True
        elif tag == "img":
            src = (attr_map.get("src") or "").strip()
            if src and not src.startswith(("data:", "http://", "https://")):
                self.external_local_assets.append(src)
        elif tag == "link":
            rel = (attr_map.get("rel") or "").lower()
            href = (attr_map.get("href") or "").strip()
            if "stylesheet" in rel and href and not href.startswith("data:"):
                self.external_local_assets.append(href)

    def handle_endtag(self, tag):
        if tag == "style":
            self.in_style = False
        elif tag == "script":
            self.in_script = False
        elif tag == "details" and self.in_details > 0:
            self.in_details -= 1
        elif tag == "th" and self.collecting_th:
            self.collecting_th = False
            self.current_table_first_th = "".join(self.th_buf).strip()
            self.table_headers.append(self.current_table_first_th)
        elif tag == "table" and self.in_table > 0:
            if self.current_table_first_th is None:
                self.table_headers.append("")
            self.in_table -= 1
        elif tag in ("ul", "ol") and self.list_stack:
            self.list_counts.append(self.list_stack.pop())

    def handle_data(self, data):
        if self.collecting_th:
            self.th_buf.append(data)
        if not self.in_style and not self.in_script:
            self.prose_chunks.append(data)


def validate_html(path: Path, require_credit: bool = True, forbidden: list[str] | None = None) -> list[str]:
    text = path.read_text(encoding="utf-8")
    auditor = ReportAuditor()
    auditor.feed(text)

    prose = " ".join(auditor.prose_chunks)
    errors = []

    if "\u2014" in prose:
        errors.append("Found forbidden em-dash (U+2014) in visible prose.")
    if "\u2013" in prose:
        errors.append("Found forbidden en-dash (U+2013) in visible prose.")
    if re.search(r"\s--\s", prose):
        errors.append("Found forbidden double-hyphen (' -- ') in visible prose.")
    for token in forbidden or []:
        if token in text:
            errors.append(f"Found forbidden string '{token}'.")
    if not auditor.has_svg_or_canvas:
        errors.append("Missing visual diagram: expected at least one <svg> or <canvas>.")
    for idx, first_th in enumerate(auditor.table_headers, 1):
        if first_th != "#":
            errors.append(f"Table #{idx} first <th> is '{first_th}' instead of '#'.")
    for idx, lst in enumerate(auditor.list_counts, 1):
        if not lst["in_details"] and lst["count"] > 5:
            errors.append(f"Top-level list #{idx} has {lst['count']} items (max 5).")
    if auditor.external_local_assets:
        errors.append(
            f"Report is not self-contained; external assets found: {', '.join(auditor.external_local_assets)}"
        )
    if require_credit and not auditor.has_credit_link:
        errors.append("Missing clickable footer credit link to https://x.com/Mr_Godot.")

    return errors


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("html_file", type=Path)
    parser.add_argument("--no-credit-check", action="store_true")
    parser.add_argument("--forbid", action="append", default=[], help="Extra forbidden string (repeatable)")
    args = parser.parse_args(argv)

    if not args.html_file.is_file():
        print(f"error: file not found: {args.html_file}", file=sys.stderr)
        return 2

    errors = validate_html(args.html_file, require_credit=not args.no_credit_check, forbidden=args.forbid)
    if errors:
        print(f"FAIL ({len(errors)} issue(s)) in {args.html_file}:")
        for idx, err in enumerate(errors, 1):
            print(f"  {idx}. {err}")
        return 1
    print(f"PASS: {args.html_file}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
