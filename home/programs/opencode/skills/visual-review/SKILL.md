---
name: visual-review
description: Capture and inspect local Playwright before/after screenshots for web UI changes. Use when preparing or updating a Gitea PR with visible changes, or when asked for a visual comparison, UI差分, or PRへのスクリーンショット添付. Works without an Actions runner.
---

# Local visual review

Keep preview setup on the developer side. Give the reviewer comparable images directly in the PR. For a local-only request, return the image paths and findings without publishing anything.

## Capture the intended change

- Check the repository rules, worktree status, PR target and changed files. Resolve the actual target ref and use its merge base with HEAD for Before. After is the candidate tree. For publication verify the captured tree matches the pushed PR head, including untracked UI files. Recapture after edits.
- Decide what to capture **before opening a browser**. Trace changed components, selectors, responsive rules and state transitions to the smallest set of visibly affected screens. Skip nonvisual changes. Choose one representative viewport per change unless different layouts are actually affected. For example, a mobile-only feed toolbar change needs just the mobile feed list. Skip the reader, home, other devices and unrelated states. For shared changes choose a representative example per distinct visual effect.
- Prefer the project's Playwright harness only if it can limit capture to those targets. For startpage check support for `--target` first, then e.g. `npm run visual:review -- --base "$target_ref" --target mobile:rss`. Repeat the flag only for additional affected targets. This replaces visual-report/. Inspect report.md and summary.json. If the harness always captures everything, use a focused temporary script instead. Never generate or upload pixel-difference images.
- Otherwise use a temporary Playwright script and the project's build or preview commands. Export the baseline to a temporary directory with git archive or use a detached temporary worktree under the main checkout's .git/wt/. Keep the developer's checkout intact. Serve each build on loopback with separate ports or in sequence. Stop only the servers you started and remove temporary worktrees when finished.
- Use the same browser, viewport, locale, timezone, clock and synthetic API fixtures on both sides. Avoid real accounts, private data, external writes and secrets. Wait for the relevant content and fonts, disable animations and hide carets. Capture the affected state, such as an expanded menu, hover or validation error.
- Inspect both images yourself. Check that the changed element is visible and that loading states, missing fonts or shifting data do not explain the difference. Recheck unexpected differences. If an expected change is missing, target the correct interaction or scroll position. Report missing captures explicitly. For a new screen, label any unavailable baseline honestly.

## Publish on Gitea

Follow the gt skill and use the existing local login. Confirm the intended repository, PR, author and head. Only publish when the user authorized PR creation or updating that PR. If CI already posted equivalent images for this head, avoid a duplicate.

1. For a new PR, create it with the requested title and body using gt. For an existing PR, keep its description intact. Use one dedicated comment beginning with `<!-- local-visual-review -->`. Locate it via `gt pr comment list "$pr" --no-input -L 1000 --json id,author,body`. Reuse only the authenticated user's own marked comment.
2. Upload inspected PNGs to the PR with `gt pr attachment upload "$pr" "$file" --name "$unique_name" --no-input --json id,name,url`. Include the short head SHA, scene and viewport in filenames. Reuse matching uploads on retries after checking the attachment list. Respect instance limits. Never embed local paths, credentials or expiring authenticated URLs.
3. Build Markdown using the returned URLs. Include the compared SHAs and a brief description of visible changes. For separate files use a Before / After table with clickable images only. For combined sheets use only Before and After columns and list scene names top to bottom. If no differences remain, replace any outdated preview with a short result for the new head.
4. Recheck the head, then use `gt pr comment "$pr" --body-file "$markdown" --no-input` or `gt pr comment edit "$comment_id" --body-file "$markdown" --no-input`. Verify the saved comment and attachment URLs. Return the PR link and disclose any partial upload or rendering failure. Do not delete old attachments without authorization.
