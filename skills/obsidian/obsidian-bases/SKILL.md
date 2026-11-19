---
name: obsidian-bases
description: Create and edit Obsidian Bases (.base) YAML files with filters, formulas, properties, summaries, and views. Use for Base schema changes where Obsidian-specific query syntax or formula behavior matters.
---

# Obsidian Bases

Build a valid, minimal Base that expresses the requested query. Preserve the vault's existing conventions and do not treat this skill as a complete language manual in context.

## Workflow

1. Inspect the target `.base` and any adjacent Bases for naming, filters, and property conventions.
2. Define the smallest working schema: global `filters`, optional `formulas`, optional property display names, then one or more `views`.
3. Run the validator before opening the file.
4. When Obsidian is available, open the Base and confirm the view renders. If it is unavailable, state that rendering was not visually verified.

Minimal shape:

```yaml
filters: 'status != "done"'

formulas:
  days_open: 'if(created, (today() - date(created)).days, "")'

properties:
  formula.days_open:
    displayName: "Days Open"

views:
  - type: table
    name: "Open"
    order:
      - file.name
      - status
      - formula.days_open
```

## Rules that commonly break Bases

- Dates subtract into a Duration. Access `.days`, `.hours`, and similar fields before using number functions.
- Guard missing properties with `if(...)` when the expression would otherwise parse an empty value.
- Quote formulas containing inner double quotes with single quotes.
- Every `formula.X` referenced in `order`, `properties`, or `groupBy` must have a matching `formulas.X`.
- View types are `table`, `cards`, `list`, and `map`; `order` and `summaries` must reference known properties or formulas.

## Validation

Run the deterministic structure validator from any working directory:

```bash
base_validator="${CODEX_HOME:-$HOME/.codex}/skills/obsidian-bases/scripts/validate_bases.py"
python3 "$base_validator" path/to/file.base
```

The validator checks YAML parsing, top-level types, view enums, formula/property/order references, and common nested-field shapes. It cannot prove that Obsidian's expression engine will accept a formula; test in Obsidian when possible.

## Load details only when needed

- Read [SYNTAX_REFERENCE.md](references/SYNTAX_REFERENCE.md) for filters, properties, view options, date arithmetic, YAML quoting, and troubleshooting.
- Read [FUNCTIONS_REFERENCE.md](references/FUNCTIONS_REFERENCE.md) when selecting or debugging an expression function.
- Use the official links at the end of those references when the target Obsidian version may have changed.
