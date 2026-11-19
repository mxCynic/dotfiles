#!/usr/bin/env python3
"""Validate one or more Obsidian JSON Canvas files."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any


NODE_TYPES = {"text", "file", "link", "group"}
SIDES = {"top", "right", "bottom", "left"}
ENDS = {"none", "arrow"}
COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")


def is_number(value: Any) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def validate(path: Path) -> list[str]:
    errors: list[str] = []
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        return [f"cannot parse JSON: {exc}"]

    if not isinstance(data, dict):
        return ["top level must be a JSON object"]

    nodes = data.get("nodes", [])
    edges = data.get("edges", [])
    if not isinstance(nodes, list):
        errors.append("nodes must be an array")
        nodes = []
    if not isinstance(edges, list):
        errors.append("edges must be an array")
        edges = []

    ids: set[str] = set()
    node_ids: set[str] = set()

    def take_id(value: Any, where: str) -> str | None:
        if not isinstance(value, str) or not value:
            errors.append(f"{where}.id must be a non-empty string")
            return None
        if value in ids:
            errors.append(f"{where}.id duplicates another node or edge: {value}")
        ids.add(value)
        return value

    for i, node in enumerate(nodes):
        where = f"nodes[{i}]"
        if not isinstance(node, dict):
            errors.append(f"{where} must be an object")
            continue

        node_id = take_id(node.get("id"), where)
        if node_id is not None:
            node_ids.add(node_id)

        node_type = node.get("type")
        if node_type not in NODE_TYPES:
            errors.append(f"{where}.type must be one of {sorted(NODE_TYPES)}")

        for key in ("x", "y", "width", "height"):
            value = node.get(key)
            if not is_number(value):
                errors.append(f"{where}.{key} must be a number")
        for key in ("width", "height"):
            value = node.get(key)
            if is_number(value) and value < 0:
                errors.append(f"{where}.{key} must not be negative")

        required = {
            "text": ("text",),
            "file": ("file",),
            "link": ("url",),
            "group": (),
        }.get(node_type, ())
        for key in required:
            if not isinstance(node.get(key), str):
                errors.append(f"{where}.{key} must be a string for type {node_type!r}")

        subpath = node.get("subpath")
        if subpath is not None and (
            not isinstance(subpath, str) or not subpath.startswith("#")
        ):
            errors.append(f"{where}.subpath must be a string beginning with '#'")

        color = node.get("color")
        if color is not None and not (
            color in {"1", "2", "3", "4", "5", "6"}
            or (isinstance(color, str) and COLOR.fullmatch(color))
        ):
            errors.append(f"{where}.color must be preset '1'..'6' or #RRGGBB")

    for i, edge in enumerate(edges):
        where = f"edges[{i}]"
        if not isinstance(edge, dict):
            errors.append(f"{where} must be an object")
            continue

        take_id(edge.get("id"), where)
        for key in ("fromNode", "toNode"):
            value = edge.get(key)
            if not isinstance(value, str) or value not in node_ids:
                errors.append(f"{where}.{key} must reference an existing node ID")
        for key in ("fromSide", "toSide"):
            value = edge.get(key)
            if value is not None and value not in SIDES:
                errors.append(f"{where}.{key} must be one of {sorted(SIDES)}")
        for key in ("fromEnd", "toEnd"):
            value = edge.get(key)
            if value is not None and value not in ENDS:
                errors.append(f"{where}.{key} must be one of {sorted(ENDS)}")

        color = edge.get("color")
        if color is not None and not (
            color in {"1", "2", "3", "4", "5", "6"}
            or (isinstance(color, str) and COLOR.fullmatch(color))
        ):
            errors.append(f"{where}.color must be preset '1'..'6' or #RRGGBB")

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
