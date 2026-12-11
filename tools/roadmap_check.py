#!/usr/bin/env python3
"""Validate roadmap dependencies and print the exact resume packet."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROADMAP = ROOT / "docs" / "roadmap"
PACKET = re.compile(r"^### ([A-Z][0-9]{2}) \| ([^\n]+)\n(.*?)(?=^### |\Z)", re.M | re.S)
FIELDS = ("Depends", "Owner", "Deliverable", "Accept when")


def load_packets(folder: Path) -> dict[str, tuple[str, Path, list[str]]]:
    result = {}
    for path in sorted(folder.glob("[0-9][0-9]-*.md")):
        for key, title, body in PACKET.findall(path.read_text(encoding="utf-8")):
            if key in result:
                raise ValueError(f"duplicate packet {key}")
            fields = {}
            for field in FIELDS:
                items = re.findall(rf"^- \*\*{field}:\*\* (.+)$", body, re.M)
                if len(items) != 1 or not items[0].strip():
                    raise ValueError(f"{key}: missing or repeated {field}")
                fields[field] = items[0]
            deps = [] if fields["Depends"] == "-" else [x.strip() for x in fields["Depends"].split(",")]
            if len(deps) != len(set(deps)):
                raise ValueError(f"{key}: duplicate dependency")
            result[key] = (title, path, deps)
    if not result:
        raise ValueError("no roadmap packets")
    visited, visiting = set(), set()

    def visit(key: str) -> None:
        if key in visiting:
            raise ValueError(f"dependency cycle at {key}")
        if key in visited:
            return
        if key not in result:
            raise ValueError(f"unknown dependency {key}")
        visiting.add(key)
        for dep in result[key][2]:
            visit(dep)
        visiting.remove(key)
        visited.add(key)

    for key in result:
        visit(key)
    return result


def validate_progress(packets: dict, progress: dict) -> tuple[str, list[str]]:
    completed, blocked = progress["done"], progress["blocked"]
    if set(completed) & set(blocked):
        raise ValueError("a packet cannot be both complete and blocked")
    for key, evidence in {**completed, **blocked}.items():
        if key not in packets or not isinstance(evidence, str) or not evidence.strip():
            raise ValueError(f"{key}: unknown packet or missing evidence/blocker")
    for done in completed:
        if any(prerequisite not in completed for prerequisite in packets[done][2]):
            raise ValueError(f"{done}: completed while prerequisites remain open")
    available = [key for key, (_, _, deps) in packets.items()
                 if key not in completed and key not in blocked and all(dep in completed for dep in deps)]
    active = progress["active"]
    if active not in available:
        raise ValueError(f"{active}: active packet is not ready")
    return active, available


def main() -> None:
    packets = load_packets(ROADMAP)
    progress = json.loads((ROADMAP / "progress.json").read_text(encoding="utf-8"))
    active, available = validate_progress(packets, progress)
    title, path, _ = packets[active]
    print(f"{progress['phase']}: {len(progress['done'])}/{len(packets)} evidence-backed packets")
    print(f"Resume: {active} | {title} ({path.relative_to(ROOT)})")
    print("Also ready:", ", ".join(x for x in available if x != active) or "none")


if __name__ == "__main__":
    main()
