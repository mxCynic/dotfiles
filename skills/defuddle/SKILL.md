---
name: defuddle
description: Extract clean Markdown from ordinary HTML pages with the Defuddle CLI, removing navigation and boilerplate. Use when reading documentation, articles, or other web pages where raw HTML would waste context. Do not use it for URLs that already return Markdown or plain text.
---

# Defuddle

Use Defuddle CLI to extract readable content from HTML pages. It removes navigation, ads, and clutter, reducing context usage.

## Workflow

1. Check availability before relying on the shortcut:

   ```bash
   command -v defuddle
   ```

2. For an ordinary HTML page, parse to Markdown:

   ```bash
   defuddle parse <url> --md
   ```

3. For a URL ending in `.md` or another endpoint that already returns Markdown/plain text, fetch it directly instead of running Defuddle.

4. If Defuddle is unavailable, use another available web-reading capability. Do not install a global package merely to read one page unless the user authorizes it.

5. If extraction fails with HTTP 401/403, JavaScript-only content, or an empty body, try an official raw/Markdown endpoint or another authoritative source. Report the access limitation rather than reconstructing unseen content from the URL or search snippets.

## Usage

Always use `--md` for markdown output:

```bash
defuddle parse <url> --md
```

Save to file:

```bash
defuddle parse <url> --md -o content.md
```

Extract specific metadata:

```bash
defuddle parse <url> -p title
defuddle parse <url> -p description
defuddle parse <url> -p domain
```

## Output formats

| Flag | Format |
|------|--------|
| `--md` | Markdown (default choice) |
| `--json` | JSON with both HTML and markdown |
| (none) | HTML |
| `-p <name>` | Specific metadata property |
