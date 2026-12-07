#!/usr/bin/env python3
"""Deterministic pre-flight linter for X drafts against x-playbook Section 3 blocks."""

import argparse
from pathlib import Path
import re
import sys

SHORTENERS = (
    "bit.ly",
    "tinyurl.com",
    "t.co",
    "ow.ly",
    "is.gd",
    "rb.gy",
    "cutt.ly",
    "buff.ly",
    "rebrand.ly",
    "shorturl.at",
)

BAIT_PATTERNS = [
    (r"\b(like|rt|repost|retweet)\s+(if|this|and)\b", "Engagement bait (like/repost ask)"),
    (r"\b(reply|comment|dm)\s+['\"]?[a-z0-9_-]+['\"]?\s+(to\s+get|for\s+the|below)\b", "Engagement bait (reply-to-get)"),
    (r"\btag\s+a\s+friend\b", "Engagement bait (tag a friend)"),
    (r"\b(follow|bookmark)\s+(me\s+)?(for\s+more|so\s+you\s+don't\s+miss)\b", "Engagement farming CTA"),
]

URL_RE = re.compile(r"https?://([^\s/]+)", re.IGNORECASE)
HASHTAG_RE = re.compile(r"(?:^|\s)#[A-Za-z0-9_]+")
MENTION_RE = re.compile(r"(?:^|\s)@[A-Za-z0-9_]{1,15}")


def lint_draft(text: str, is_reply: bool = False) -> dict:
    blocks = []
    warnings = []
    signals = []

    for pattern, reason in BAIT_PATTERNS:
        if re.search(pattern, text, re.IGNORECASE):
            blocks.append(f"Section 3 #1: {reason}")

    urls = URL_RE.findall(text)
    for host in urls:
        clean_host = host.lower().split(":")[0]
        if any(clean_host == s or clean_host.endswith("." + s) for s in SHORTENERS):
            blocks.append(f"Section 3 #7 / Section 2 #13: URL shortener detected ({clean_host})")

    hashtags = HASHTAG_RE.findall(text)
    if hashtags:
        warnings.append(f"Section 2 #18 / Section 3 #6: Remove hashtags ({', '.join(h.strip() for h in hashtags)})")

    mentions = [m.strip() for m in MENTION_RE.findall(text)]
    if urls and mentions and not is_reply:
        warnings.append(
            f"Section 3 #6: Link post contains @mention ({', '.join(mentions)}); confirm they follow you to avoid SpamHighRecall"
        )

    if is_reply and urls:
        warnings.append("Section 3 #9: Link in a reply under someone else's post risks Grok promo label (14-day penalty)")

    if "\u2014" in text:
        warnings.append("Style: em-dash detected; replace with punctuation or plain words to avoid LLM-slop cues")

    char_count = len(text.strip())
    if char_count > 280:
        warnings.append(f"Length: {char_count} chars (over 280 standard root post limit; requires Premium or trimming)")

    if not is_reply:
        signals.append("Root post (travels to non-followers, Section 2 #1)")
    if urls and not any("shortener" in b.lower() for b in blocks):
        signals.append("Direct URL in body (Section 2 #12-13; confirm 1 line of context)")
    if "?" in text and not blocks:
        signals.append("Contains a question (Section 2 #6; confirm it is genuine, not bait)")

    verdict = "BLOCK" if blocks else ("WARN" if warnings else "PASS")
    return {
        "verdict": verdict,
        "char_count": char_count,
        "blocks": blocks,
        "warnings": warnings,
        "signals": signals,
    }


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--text", help="Draft post text")
    group.add_argument("--file", type=Path, help="Path to a text file containing the draft")
    parser.add_argument("--reply", action="store_true", help="Treat draft as a reply to another account")
    args = parser.parse_args(argv)

    text = args.text if args.text is not None else args.file.read_text(encoding="utf-8")
    result = lint_draft(text, is_reply=args.reply)

    print(f"Verdict: {result['verdict']} ({result['char_count']} chars)")
    if result["blocks"]:
        print("\nHard blocks (must fix):")
        for idx, item in enumerate(result["blocks"], 1):
            print(f"  {idx}. {item}")
    if result["warnings"]:
        print("\nWarnings:")
        for idx, item in enumerate(result["warnings"], 1):
            print(f"  {idx}. {item}")
    if result["signals"]:
        print("\nPositive signals:")
        for idx, item in enumerate(result["signals"], 1):
            print(f"  {idx}. {item}")

    return 1 if result["verdict"] == "BLOCK" else 0


if __name__ == "__main__":
    sys.exit(main())
