# Maintaining This Wiki

## Source of truth

The wiki pages live in the repository under `docs/wiki/`.
They are the source of truth. The GitHub wiki is a
mirror — it is published from `docs/wiki/` by the
Publish Wiki workflow (`.github/workflows/wiki.yml`) on
every push to `main` that touches `docs/wiki/**`, and on
manual dispatch.

## How to change a page

1. Edit the file in `docs/wiki/`.
2. Keep the Next chain unbroken: every page in the
   reading order ends with a `Next:` line pointing at
   the following page, and the last page links back to
   [Home](Home).
3. Check your links: `python3 -m pytest tests/` from the
   repo root verifies every internal link resolves and
   the Next chain is complete.
4. Open a pull request. The wiki publishes itself on
   merge to `main`.

## Never edit in the wiki editor

Edits made directly in the GitHub wiki editor are
overwritten on the next publish. If you see something
wrong on the wiki, fix it in `docs/wiki/` instead.

## First run

The wiki's git repository does not exist until the first
page is created in the Wiki tab on GitHub. If the Publish
Wiki workflow fails at the clone step, create any first
page in the Wiki tab and re-run the workflow.

## Style

- Write like a person explaining something to a
  colleague, not like a manual. Short sentences.
- Commands in code blocks, with the expected output
  right after them.
- Every "expected output" block must be real observed
  output or explicitly labelled as an example.
- No placeholders or filler text in shipped pages.

Next: [Home](Home)
