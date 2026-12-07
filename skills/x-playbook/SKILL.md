---
name: x-playbook
description: Scored playbook for posting, replying, and growing an account on X (Twitter), grounded in the live X For You code (xai-org/x-algorithm, snapshot 2026-10-28). Each action has a 0 to 100 score and the exact code or staff reason. Use when drafting or reviewing an X post, thread, reply, or launch plan, or when asked "will this post do well on X", "review this tweet", "X strategy", or "Twitter playbook".
---

Score every X draft against section 2 and block anything in section 3 before showing it to the user. Agents never post automatically: the human posts every action by hand.

# X Playbook (2026-10-28, by [@Mr_Godot](https://x.com/Mr_Godot))

Sources, in order of trust:
1. Code: `https://github.com/xai-org/x-algorithm` (file paths below are relative to that repository). Weights come from `home-mixer/params/param.rs` (production config mirror, snapshot 2026-10-27). `vm-ranker/params.rs` holds older defaults under the same keys (`favorite` 0.5, `not interested` -47.52); treat `param.rs` as live.
2. X staff statements, with URL and date.
3. Creator consensus, explicitly labeled as such.

## 1. How a post gets ranked (5 facts)

1. Score = sum of (weight x the viewer's predicted probability of each action). Weights multiply predictions, not raw counts (`xai-value-model/scoring.rs:69-140`).
2. Only root posts reach non-followers. Replies and reposts are filtered out for non-followers (`home-mixer/filters/oon_retweet_reply_filter.rs:17-28`), and followers see at most one post per conversation (`home-mixer/filters/dedup_conversation_filter.rs:19-49`).
3. Non-followers see a post at `0.75` of its score. Followers also see your replies and reposts at `0.75` (`scoring.rs:206-215`).
4. A post lives 48 h in For You (`home-mixer/params/config.rs:40`). Small accounts get one extra cold-start lift in the first 2 h (section 4).
5. A net-negative prediction (not interested, mute, block, report) drops the post below every positive post for that viewer. Negative feedback is a cliff, not a slope (`scoring.rs:161-170`).

## 2. Actions, scored (0 to 100)

Scores start from the code weight of the signal earned, then adjust for author control and first-2-hour leverage.

Signal weights (`param.rs:396-515`): share via copy link `20`, reply `5` (`20` from a mutual follow on a root post), quote `5`, share via DM `5`, follow author `4`, share `2`, repost `1`, favorite (like) `0.66`, click dwell `0.4`, click `0.3`, open link `0.2`, dwell `0.05`, photo expand `0.05`, video open `0.02`, video view `0`. Negative: report `-234`, mute `-58.8`, not interested `-52.272`, block `-31.2`.

| # | Action | Score | Why | What moved the score |
|---|---|---|---|---|
| 1 | Put the whole message in a root post: hook, media, link | 95 | Only the root travels to non-followers and only one post per thread shows. Putting the link in reply 5 hides it. | Structural gate: without it the other scores do not apply |
| 2 | Avoid every negative trigger (section 3) | 95 | One net-negative prediction drops the post below all positive posts; some spam labels remove non-follower reach for 7 days. | Guard rail; failure hurts the entire account |
| 3 | Build mutual follows with your real niche audience | 90 | A mutual's reply on a root post weighs `20` instead of `5` (`xai-value-model/weights.rs:84-91`; `docs/BIDIRECTIONAL_BOOST_CHANGE.md`). | Highest in-network weight; fully controllable over weeks |
| 4 | Make posts people save and forward (demo clip, benchmark + method, how-to, checklist) | 88 | Copy link (`20`) and DM share (`5`) are the top positive weights. | Top weight; driven by real usefulness, never asks |
| 5 | Stay on X for the first 2 h after a root post; reply by hand to every reply | 85 | Cold start picks posts by likes per Home view in the first 2 h (`home-mixer/scorers/author_cold_start.rs:243-283`). Replies weigh `5` to `20`. | Moved up for timing: the 2 h window decides the lift |
| 6 | Ask a real question your audience wants to answer | 70 | Reply weight `5` (`20` from mutuals). A genuine question is not bait; "like if" and "tag a friend" are (section 3). | Moved down: Grok judges the line between question and bait |
| 7 | State a sharp, checkable claim (numbers with method) | 68 | Invites quotes (`5`) and replies. Risks "not interested" if it reads like hype. | Moved down by negative-signal risk |
| 8 | Make the profile convert: photo, clear bio, pinned post with clean link | 65 | Follow author weight `4`. Default avatar or unconfirmed email/phone silences notifications (`visibility-filtering/rules/levels.rs:38-89`). | One-time setup with lasting payoff |
| 9 | Space root posts at least 3 to 4 h apart; at most 3 to 5 per day | 65 | Your 2nd post in one feed load keeps `62.5%` of its score, the 3rd `43.75%`, floor `25%` (`scoring.rs:183-204`). | Prevents self-throttling penalty |
| 10 | Write hand-made replies in threads of bigger accounts with an overlapping audience | 60 | Replies do not travel in For You, but sit in that thread and drive profile visits and follows. Reply ranking uses "liked by root author" and verified status (`phoenix/xrex/models/recsys_reply_two_tower_v2_model.py:150-162`). | Primary growth loop for small accounts |
| 11 | Use native media that stops the scroll (screenshot, demo clip) | 55 | Dwell `0.05`, click dwell `0.4`, photo expand `0.05`. Video length does not matter today (`video_view` weight is `0`). | Small direct weight, essential scroll-stopper |
| 12 | Put the link in the post body with one line saying what the reader gets | 50 | No link penalty in code; `open_link` is `+0.2`. X staff: "post the link in the body ... provide sufficient context" (https://x.com/nikitabier/status/2043428612108644848, 2026-04-13). | Neutral in code; test on your own audience |
| 13 | Link directly to your domain or app store; never use URL shorteners | 50 | A `LOW_QUALITY` or `BAD` verdict on any redirect hop labels the post spam for non-followers (`botmaker-rules/scarecrow/bot/LQ_Tweets_With_LQ_URL_Verdict_At_Mention_To_NonFollower_v2.bot`). | Guard rail |
| 14 | Self-thread for depth under a strong root | 40 | Increases click dwell (`0.4`) for readers who open the root. Replies never travel on their own. | Good for depth, low standalone reach |
| 15 | Post in one relevant X Community with tailored copy | 35 | Community posts became visible outside communities on 2025-02-03. Counts as a root post for spacing. | Unproven; monitor per niche |
| 16 | Post on weekday mornings (Tue to Thu, 8 to 11 AM ET for US tech) | 30 | Hour of day is a learned model feature (`phoenix/xrex/configs/xrecsys.py:295-318`). | Creator consensus only |
| 17 | X Premium | 25 | No direct ranking multiplier in the 2026 code. Adds trust in spam checks (`user-cred-v2/UserCredV2App.scala:173-175`), long posts, and Articles. | Indirect only |
| 18 | Hashtags | 0 | No positive weight. Hashtag stacking triggers spam classifiers. | Use none |

## 3. Never do (hard blocks that strip non-follower reach)

| # | Never | Code or source |
|---|---|---|
| 1 | Engagement bait: "like if", "repost if", "reply X to get", "tag a friend", vote asks | Grok post classifier labels baiting/farming `SpamHighRecall` with no exemption (`grox/flows/ptos/task_write_safety_post_annotations_result_sink.py:233-248`); https://x.com/nikitabier/status/2034668641304895664 (2026-03-19) |
| 2 | Post unedited LLM text | `llm_slop_user` applies `SpamHighRecall` for 7 days (`abuse-enforcement-service/service-lib/rules/enforcement_user.yaml:112-120`). Always write or rewrite key lines in your own voice. |
| 3 | Automate replies, likes, follows, DMs, or mentions | Unsolicited API replies are blocked since 2026-02-23 (https://x.com/nikitabier/status/2026107397044109347); behavior model tracks action cadence and bursts (`bdsm/README.md:31-41`). |
| 4 | Engagement pods, group-chat link drops, alt accounts | Engagement on posts not served via Home has zero ranking effect (`param.rs:367-395`); alt-account edges are stripped from trust scoring (`UserCredV2App.scala:102-118`). |
| 5 | Repeat identical text across posts or replies; delete and repost | `COPYPASTA_SPAM` (`BBQDuplicateTextProd.bot`, `BBQDuplicateTextRepliesProd.bot`) |
| 6 | Stack hashtags or `@mention` non-followers in a link post | Can trigger `SpamHighRecall` (bot 5239); blocks/reports from cold mentions penalize account spam score (`RateBasedLabels.scala:186-229`). |
| 7 | Pin a post with a shortener or low-quality URL | Account-wide `SpamHighRecall` for 7 days (`PinnedLowQualityOrBadUrl.bot`) |
| 8 | Rage bait, pile-ons, off-topic promo | Not interested `-52.272`, mute `-58.8`, block `-31.2`, report `-234` per viewer (negative cliff, section 1 fact 5) |
| 9 | Promotional replies under other people's posts | Grok reply score `>= 0.97` triggers a 14-day label (`GroxTweetProcessor.bot`). Self-replies are exempt. |
| 10 | Optimize for obsolete 2023 weights | See section 6 |

## 4. Launch recipe (small account, under 50,000 followers)

1. Night before: profile photo, confirmed email and phone, clear product bio. Tell supporters when the launch goes out so they follow the account; never send them a direct post link to farm likes.
2. Launch post: one self-contained root post with the hook, a native demo clip or screenshot, and the direct link with one line of context.
3. First 2 h: stay on X and reply by hand. Cold start lifts one eligible original post per feed load to roughly position 16 when it is under 2 h old and under 200 Home views, ranked by likes per Home view (`author_cold_start.rs:188-283`).
4. Follow-ups: publish new root posts with distinct angles and fresh wording, spaced 3 to 4 h apart.
5. Next 48 h: answer every reply and share fixes built from user feedback. After 48 h the post ages out of For You.

## 5. Steady account growth (between launches)

1. Follow and genuinely engage with 100 to 200 real builders in your niche; mutual follows raise their root-post reply weight from `5` to `20`.
2. Daily: 5 to 10 hand-written replies on relevant threads from slightly larger accounts. Zero links, zero self-promo.
3. Root posts carry reach: 1 to 3 per day, each concrete enough to forward (demo, measured benchmark with method, real engineering lesson).
4. Likes and reposts from credible accounts raise account trust within 7 days (`user-cred-v2` PageRank; trust above `54` exempts the account from most spam rules via `IsHighPageRankUser.df`).
5. Move at human pace; avoid bursts of follows or likes.

## 6. Superseded 2023 weights (do not use)

Gone in the 2026 code: author-engaged reply `75`, reply `13.5`, profile click `12`, report `-369`, Blue verified 4x/2x multiplier, TweepCred follower/following ratio penalty, link and unknown-language multipliers.

## 7. How an agent reviews a draft

1. Run the deterministic pre-flight linter first:
   ```bash
   python3 scripts/lint-draft.py --text "<draft>"
   ```
   Any section 3 hit blocks the draft immediately.
2. Check: root post is self-sufficient (section 2 #1), wording is not repeated from the last 7 days (section 3 #5), direct domain link has 1 line of context (section 2 #12-13).
3. Return a concise review:
   - **Verdict**: `PASS` or `BLOCK` (citing section 3 rule numbers)
   - **Signals hit**: section 2 rows and scores
   - **Top 1 improvement**: the single edit that adds the most reach or shareability
   - **Revised draft**: ready for the author to add at least one line in their own words
4. Never post, like, follow, reply, or DM automatically.
