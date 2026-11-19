#!/usr/bin/env python3
"""Validate the structure of one or more Obsidian Base files."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError:
    print(
        "PyYAML is required. Run: uv run --with pyyaml python "
        "<this-script> <file.base>",
        file=sys.stderr,
    )
    raise SystemExit(2)


VIEW_TYPES = {"table", "cards", "list", "map"}
DIRECTIONS = {"ASC", "DESC"}


def validate_filter(value: Any, where: str, errors: list[str]) -> None:
    if isinstance(value, str):
        return
    if not isinstance(value, dict):
        errors.append(f"{where} must be a string or an object")
        return
    if not value:
        errors.append(f"{where} must not be empty")
        return
    for key, child in value.items():
        if key not in {"and", "or", "not"}:
            errors.append(f"{where}.{key} is not a supported filter operator")
            continue
        if not isinstance(child, list):
            errors.append(f"{where}.{key} must be an array")
            continue
        for i, item in enumerate(child):
            validate_filter(item, f"{where}.{key}[{i}]", errors)


def validate(path: Path) -> list[str]:
    errors: list[str] = []
    try:
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, yaml.YAMLError) as exc:
        return [f"cannot parse YAML: {exc}"]

    if data is None:
        return ["file is empty"]
    if not isinstance(data, dict):
        return ["top level must be a YAML mapping"]

    if "filters" in data:
        validate_filter(data["filters"], "filters", errors)

    formulas = data.get("formulas", {})
    if not isinstance(formulas, dict):
        errors.append("formulas must be a mapping")
        formulas = {}
    else:
        for name, expression in formulas.items():
            if not isinstance(name, str) or not name:
                errors.append("formula names must be non-empty strings")
            if not isinstance(expression, str):
                errors.append(f"formulas.{name} must be a string expression")

    properties = data.get("properties", {})
    if not isinstance(properties, dict):
        errors.append("properties must be a mapping")
        properties = {}
    for name, settings in properties.items():
        if not isinstance(settings, dict):
            errors.append(f"properties.{name} must be a mapping")
            continue
        if isinstance(name, str) and name.startswith("formula."):
            formula_name = name.removeprefix("formula.")
            if formula_name not in formulas:
                errors.append(
                    f"properties references undefined formula: {formula_name}"
                )
        display_name = settings.get("displayName")
        if display_name is not None and not isinstance(display_name, str):
            errors.append(f"properties.{name}.displayName must be a string")

    summaries = data.get("summaries", {})
    if not isinstance(summaries, dict):
        errors.append("summaries must be a mapping")
    else:
        for name, expression in summaries.items():
            if not isinstance(expression, str):
                errors.append(f"summaries.{name} must be a string expression")

    views = data.get("views")
    if not isinstance(views, list) or not views:
        errors.append("views must be a non-empty array")
        return errors

    for i, view in enumerate(views):
        where = f"views[{i}]"
        if not isinstance(view, dict):
            errors.append(f"{where} must be a mapping")
            continue
        if view.get("type") not in VIEW_TYPES:
            errors.append(f"{where}.type must be one of {sorted(VIEW_TYPES)}")
        if "name" in view and not isinstance(view["name"], str):
            errors.append(f"{where}.name must be a string")
        if "filters" in view:
            validate_filter(view["filters"], f"{where}.filters", errors)

        limit = view.get("limit")
        if limit is not None and (
            not isinstance(limit, int) or isinstance(limit, bool) or limit < 0
        ):
            errors.append(f"{where}.limit must be a non-negative integer")

        order = view.get("order", [])
        if not isinstance(order, list) or any(not isinstance(item, str) for item in order):
            errors.append(f"{where}.order must be an array of strings")
            order = []

        group = view.get("groupBy")
        if group is not None:
            if not isinstance(group, dict):
                errors.append(f"{where}.groupBy must be a mapping")
            else:
                if not isinstance(group.get("property"), str):
                    errors.append(f"{where}.groupBy.property must be a string")
                direction = group.get("direction")
                if direction is not None and direction not in DIRECTIONS:
                    errors.append(
                        f"{where}.groupBy.direction must be one of {sorted(DIRECTIONS)}"
                    )

        references = list(order)
        if isinstance(group, dict) and isinstance(group.get("property"), str):
            references.append(group["property"])
        view_summaries = view.get("summaries", {})
        if not isinstance(view_summaries, dict):
            errors.append(f"{where}.summaries must be a mapping")
        else:
            references.extend(str(name) for name in view_summaries)
        for reference in references:
            if reference.startswith("formula."):
                formula_name = reference.removeprefix("formula.")
                if formula_name not in formulas:
                    errors.append(
                        f"{where} references undefined formula: {formula_name}"
                    )

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="+", type=Path)
    args = parser.parse_args()

    failed = False
    for path in args.files:
        errors = validate(path)
        if errors:
            failed = True
            print(f"{path}: invalid")
            for error in errors:
                print(f"  - {error}")
        else:
            print(f"{path}: valid")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
