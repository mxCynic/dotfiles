---
name: pi-delegate
description: Delegate bounded, independent work to the local pi CLI, especially read-only repository surveys, test or log analysis, implementation drafts, and independent review. Use when pi delegation is requested or would save substantial context; keep final judgment and validation with Codex.
---

# Pi Delegate

Treat `pi` as a secondary worker, not as the final owner of the task. Give it a
self-contained brief, constrain its tools and file scope, then review its evidence
or changes before relying on them.

## Choose The Work

Delegate when the subtask is independent, bounded, and expensive enough to justify
describing it: repository surveys, broad code search, test or log analysis, an
isolated implementation, or an independent review.

Handle directly when the task is quick, needs most of the current conversation,
has unclear requirements, or consists mainly of transferring context to another
model.

Do not delegate secrets, credential handling, destructive operations, deployments,
or unapproved external writes. Pi shares this filesystem and may send task content
to its configured model provider.

## Prepare The Brief

Inspect the current status before allowing writes and avoid overlapping edits in
the same files. The brief must state:

- the absolute working directory and requested outcome;
- the files or directories in scope, and anything explicitly out of scope;
- whether the worker is read-only, may edit, and may run tests;
- relevant commands already tried, constraints, and known failures;
- the required response: findings with `file:line` references, patches and test
  results, or a review with prioritized issues;
- that it must not commit, push, deploy, install packages, or change configuration
  unless the user explicitly authorized that action.

Ask for uncertainty to be called out. Never put API keys or other secrets in the
prompt.

## Invoke Pi

Confirm the command is available:

```bash
command -v pi
```

For a read-only investigation, disable extensions and skills unless they are
needed, use a fresh session, and allow only inspection tools:

```bash
pi --no-session --no-extensions --no-skills \
  --tools read,grep,find,ls \
  -p '<self-contained delegation brief>'
```

For an isolated edit, explicitly allow the mutation tools and any necessary test
command:

```bash
pi --no-session --no-extensions --no-skills \
  --tools read,grep,find,ls,edit,write,bash \
  -p '<scoped implementation brief>'
```

For an iterative subtask, use a named session under a temporary session directory
instead of repeatedly restarting from scratch. Select a model only when the user
requests one or the task has a concrete model-dependent requirement.

Network access and filesystem writes still require the same authorization as any
other action in the main task. If pi reports an authentication, model, timeout, or
connectivity error, do not retry indefinitely or expose credentials. Report the
failure and continue locally when practical.

## Fallback When Pi Is Unavailable

Never make `pi` availability a single point of failure. Use this fallback ladder:

1. For a missing binary, invalid authentication, unavailable model, or unsupported
   capability, switch immediately to the main Codex session. Do not retry a known
   credential failure.
2. For a timeout or transient connection failure, make at most one bounded retry.
   If it still fails, continue locally.
3. Continue the subtask with Codex's own read, search, edit, and test tools. Keep
   the same file scope, authorization limits, and validation requirements that
   would have applied to pi.
4. If pi stopped after writing files, inspect the partial diff before continuing.
   Do not automatically discard pi's changes. Finish them if they are correct, or
   isolate and explain incorrect changes; revert only with proper authorization.
5. For work that specifically needs an independent reviewer or a second
   implementation, use another already-authorized local agent harness when one is
   available. Otherwise complete the work in the main session and explicitly note
   that the result lacks independent cross-checking. Never install or invoke an
   alternative service silently.

State the fallback outcome briefly in the final response, for example: "pi 不可用，
已由主会话完成并验证" or "pi 部分修改后失败，已检查并补全其改动". A fallback is
successful only when the requested outcome and its normal verification are
complete, not merely when the failure has been reported.

## Review The Result

Treat pi output as evidence to inspect, not as a completed handoff. Verify important
claims, inspect every changed file and diff, and rerun the relevant tests. Use
`jj status` and `jj diff` in this repository when available. Preserve unrelated
working-copy changes.

Summarize what was delegated, what pi contributed, and any remaining uncertainty.
Codex remains responsible for resolving conflicts and giving the user the final
answer.
