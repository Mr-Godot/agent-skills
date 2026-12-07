# `/x-playbook`: Code-Grounded X (Twitter) Posting and Launch Playbook

**Part of [`Mr-Godot/agent-skills`](../../README.md).** Scored 0 to 100 playbook for drafting, reviewing, and launching on X, grounded directly in the live `xai-org/x-algorithm` production weights (`home-mixer/params/param.rs`) rather than recycled 2023 myths.

Research and playbook compiled by [@Mr_Godot](https://x.com/Mr_Godot).

## Quickstart

```bash
# Install the skill from repo root
./install.sh --skill x-playbook

# Run the deterministic pre-flight draft linter before posting
python3 skills/x-playbook/scripts/lint-draft.py \
  --text "Shipped a two-tier edge cache that cut P95 from 142 ms to 18 ms. Full architecture diagram and benchmarks: https://example.com/blog/edge-cache"
```

## What `scripts/lint-draft.py` catches automatically

| # | Check | Action |
|---|---|---|
| 1 | Engagement bait (`like if`, `repost if`, `reply X to get`, `tag a friend`) | Hard `BLOCK` (exit 1) |
| 2 | URL shorteners (`bit.ly`, `tinyurl.com`, `t.co`, etc.) | Hard `BLOCK` (exit 1) |
| 3 | Hashtags (`#tag`) | Warning (0 weight, spam risk) |
| 4 | `@mention` inside a link post | Warning (spam risk if non-follower) |
| 5 | Link inside a reply to another account | Warning (14-day Grok promo label risk) |
| 6 | Em-dashes (`\u2014`) and >280-char root post length | Warning |

## Tests

```bash
python3 -m unittest discover -s skills/x-playbook/tests -v
```
