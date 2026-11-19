# Hunk diff review with Jujutsu

Hunk is a review-first terminal diff viewer that detects jj checkouts and accepts native revsets. Treat it as a presentation and collaboration layer: `jj` remains authoritative for repository state and all mutations.

Official references:

- [Review with an agent](https://hunk.dev/docs/agents/review-with-an-agent/)
- [Live session control](https://hunk.dev/docs/agents/live-session-control/)
- [Comments and annotations](https://hunk.dev/docs/agents/comments-and-annotations/)
- [Agent context](https://hunk.dev/docs/agents/agent-context-and-stml/)
- [Hunk review skill](https://hunk.dev/docs/agents/review-skill/)

## Boundaries

- Do not run the interactive TUI on the user's behalf. Ask the user to launch `hunk diff`, `hunk show`, or `hunk patch` in their terminal.
- If the user says a Hunk window is open but no session is visible, the agent sandbox may be blocking Hunk's loopback daemon. Permit local loopback access and retry; do not expose the daemon remotely.
- Hunk comments and highlights are ephemeral review aids. They do not modify the jj change, resolve a jj conflict, or replace tests/checks.
- A visible conflict in Hunk does not replace `jj status` and `jj resolve`; inspect the actual jj revision and resolve it through jj.
- Hunk has no whitespace-check command comparable to `git diff --check`. Use formatters, linters, tests, and `jj status` as appropriate. In a co-located Git workspace, `git diff --check` may be used only when Git sees the same changes and read-only inspection is sufficient.

## Open a jj review

These commands are for the user's terminal:

```bash
hunk diff                    # current jj working-copy changes
hunk diff --watch            # reload as the working tree changes
hunk diff @- @               # compare two revisions or revsets
hunk show @-                 # inspect a revision
hunk diff --files old new    # compare two concrete files
hunk patch change.patch      # inspect a patch file
```

Hunk auto-detects jj; do not translate revisions to Git SHAs first. If auto-detection is unsuitable, the repository configuration can explicitly set the VCS, but change it only when the user asks.

For a stable agent-readable fallback, use normal jj output:

```bash
jj diff
jj diff -r <rev> --git
jj show <rev>
```

## Control a live review

Use structured session data before reading raw patches:

```bash
hunk session list --json
hunk session get --repo . --json
hunk session context --repo . --json
hunk session review --repo . --json
```

`review --json` exposes the file and hunk structure. Add data only when needed:

```bash
hunk session review --repo . --include-notes --json
hunk session review --repo . --include-patch --json
```

Full patches can overwhelm the agent context. Prefer `jj diff` for selected files or revisions after using the JSON review to decide what matters.

Navigate the user's visible review:

```bash
hunk session navigate --repo . --file path/to/file --hunk 1
hunk session navigate --repo . --file path/to/file --new-line 42
hunk session navigate --repo . --old-line 42
hunk session navigate --repo . --next-comment
hunk session navigate --repo . --prev-comment
```

Hunk's hunk numbers and line numbers are 1-based. Absolute navigation requires one file and exactly one of `--hunk`, `--old-line`, or `--new-line`.

Reload the window when the requested review target changes:

```bash
hunk session reload --repo . -- diff
hunk session reload --repo . -- show @-
hunk session reload --repo . -- diff @- @ -- path/to/file
```

Always put `--` before the nested `diff` or `show` command.

## Annotate the review

Leave a focused note directly beside the line being discussed:

```bash
hunk session comment add \
  --repo . \
  --file path/to/file \
  --new-line 42 \
  --summary "This branch can leave the array empty" \
  --rationale "The downstream loop assumes at least one element." \
  --focus
```

Use `--author` when the note source should be explicit. Use `--focus` sparingly to move the user's viewport and reveal agent notes. Hunk exposes agent notes with `a`.

For several findings, submit one validated batch rather than many commands:

```bash
printf '%s\n' \
  '{"comments":[{"filePath":"path/to/file","newLine":42,"summary":"Check this boundary"}]}' \
  | hunk session comment apply --repo . --stdin --focus
```

Read the user's own review questions and answer in context:

```bash
hunk session comment list --repo . --type user --json
hunk session comment add --repo . --reply-to <note-id> --summary "Addressed in the latest revision"
```

Use temporary character-range highlights to point at the exact expression:

```bash
hunk session highlight add \
  --repo . --file path/to/file --new-line 42 \
  --start 6 --end 19 --focus
hunk session highlight clear --repo .
```

Highlight offsets are zero-based, end-exclusive UTF-16 code units. Clear attention marks before moving to a different topic.

## Load Hunk's own agent guidance

Read the version-matched bundled skill rather than relying on remembered commands:

```bash
hunk skill show hunk-review
```

Older Hunk versions may only support:

```bash
hunk skill path hunk-review
```

Then read the printed file. Hunk's published [Markdown docs](https://hunk.dev/llms.txt) are also available for agent consumption.

Check and update the installed Hunk version when compatibility matters:

```bash
hunk update --check
hunk update
```

Do not update Hunk, install extensions, or change the daemon merely to complete an ordinary review unless the user requests it or the current version cannot support the requested workflow.

## Review handoff patterns

The official workflow is human-in-the-loop:

1. The user opens Hunk and keeps the window visible.
2. The agent reads the review structure as JSON.
3. The agent pulls only the diff content needed for judgment.
4. The agent navigates, comments, or highlights.
5. The user reviews the annotated hunks and decides what to change.
6. Any actual code or revision mutation happens through jj.

Community extensions explore adjacent patterns. These are optional and may require a newer Hunk or extension API; install them only on request:

- [`hunk-checkpoint`](https://github.com/dorshinar/hunk-checkpoint): reviews only the delta produced by each agent turn.
- [`hunk-verdict`](https://github.com/LandonSchropp/hunk-verdict): sends approve, deny, or comment decisions back to a listening agent.
- [`hunk-why`](https://github.com/bottercode/hunk-why): maps stored coding-agent transcripts to diff hunks and produces agent-context notes.
- [`hunk-guide`](https://github.com/brettinternet/hunk-guide): turns a changeset into an ordered, cross-file narrative for guided review.

Use the ecosystem to improve the review loop, not as a substitute for jj state inspection or validation.
