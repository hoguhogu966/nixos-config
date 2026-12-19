---
name: visual-review
description: Capture and inspect before-and-after screenshots of affected web UI screens with Playwright locally. Use when preparing or updating a GitHub.com or Gitea PR with visible changes, comparing UI changes, or attaching screenshots to a PR. No Actions runner required.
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

## Choose the PR host

Use the target PR URL or base repository to choose GitHub.com (`gh`) or Gitea (`gt`), especially when pushing from a fork. Confirm the intended repository, PR, author and head. Only publish when the user authorized PR creation or updating that PR. If CI already posted equivalent images for this head, avoid a duplicate.

## Publish on GitHub.com with gh

1. Check `gh auth status --hostname github.com` and `gh pr comment --help` for `--attach`. If unavailable, keep the images local and report the limitation. Never silently switch to public image hosting or commit screenshots. Set `repo` to the base OWNER/REPO and `pr` to the PR number. For an authorized new PR, use `gh pr create -R "$repo" --base "$base" --head "$head" --title "$title" --body-file "$body"` first. For a fork use OWNER:BRANCH as the head. Keep existing descriptions intact.
2. Check `gh pr view "$pr" -R "$repo" --json url,headRefOid,author` against the captured revision. Inspect all conversation comments with `gh api --hostname github.com --paginate "repos/$repo/issues/$pr/comments?per_page=100" --jq '.[] | {id,author:.user.login,body,html_url}'`. Identify your own comments using `gh api --hostname github.com user --jq .login`. Skip an equivalent preview. If no changes remain, update an outdated marked preview with a text-only result.
3. In the directory containing the inspected PNGs, prepare `preview.md` with the marker as its first line, the actual compared SHAs, a short description and only affected rows. Use the same relative paths in Markdown and flags so gh rewrites the references to uploaded assets.

   ```markdown
   <!-- local-visual-review -->
   Mobile RSS toolbar · BASE → HEAD

   Before | After
   --- | ---
   ![Before](./before.png) | ![After](./after.png)
   ```

4. Recheck the head and latest own comment immediately before writing. For a new preview run:

   ```sh
   gh pr comment "$pr" -R "$repo" --body-file ./preview.md \
     --attach ./before.png --attach ./after.png
   ```

   For a combined Before / After sheet, reference and attach it once. Add `--edit-last` only if your latest comment is the marked preview. If a later unrelated comment exists, leave it intact and post a new marked preview for the new revision. Never blindly edit the last comment.
5. Read back the saved comment using the paginated query above. Verify the head SHA and each expected remote image reference, with no local paths or duplicate attachments. Check for partial success before retrying. Return the comment URL and disclose any missing images or unverified rendering.

## Publish on Gitea

Follow the gt skill and use the existing local login.

1. For a new PR, create it with the requested title and body using gt. For an existing PR, keep its description intact. Use one dedicated comment beginning with `<!-- local-visual-review -->`. Locate it via `gt pr comment list "$pr" --no-input -L 1000 --json id,author,body`. Reuse only the authenticated user's own marked comment.
2. Upload inspected PNGs to the PR with `gt pr attachment upload "$pr" "$file" --name "$unique_name" --no-input --json id,name,url`. Include the short head SHA, scene and viewport in filenames. Reuse matching uploads on retries after checking the attachment list. Respect instance limits. Never embed local paths, credentials or expiring authenticated URLs.
3. Build Markdown using the returned URLs. Include the compared SHAs and a brief description of visible changes. For separate files use a Before / After table with clickable images only. For combined sheets use only Before and After columns and list scene names top to bottom. If no differences remain, replace any outdated preview with a short result for the new head.
4. Recheck the head, then use `gt pr comment "$pr" --body-file "$markdown" --no-input` or `gt pr comment edit "$comment_id" --body-file "$markdown" --no-input`. Verify the saved comment and attachment URLs. Return the PR link and disclose any partial upload or rendering failure. Do not delete old attachments without authorization.
