"""Validate Android evidence without conflating a planned matrix and a device run."""
import datetime
import json
import math
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
FIELDS = ("model", "os_build", "build_sha", "run_date", "result")


def nonempty(value):
    return isinstance(value, str) and bool(value.strip())


def check_matrix(data):
    errors = []
    plan, actions, rows = (data.get(key) for key in ("build_plan", "actions", "devices"))
    if not isinstance(plan, dict) or not all(nonempty(plan.get(k)) for k in ("engine", "variant", "orientation", "abi", "test_window")):
        errors.append("Missing build plan and target settings")
    if not isinstance(actions, dict) or not actions or not all(nonempty(v) for v in actions.values()):
        errors.append("Missing action definitions")
        actions = {}
    if not isinstance(rows, list) or not all(isinstance(row, dict) for row in rows):
        return errors + ["Missing device rows"]
    if sorted(str(row.get("tier")) for row in rows) != ["high", "low", "mid"]:
        errors.append("Each tier must appear exactly once: low, mid, high")
    for row in rows:
        tier, status = row.get("tier"), row.get("status")
        if not nonempty(row.get("target")):
            errors.append(f"{tier}: missing test target")
        if status == "untested":
            if any(row.get(k) for k in ("build_sha", "run_date", "actions", "result", "measurements")):
                errors.append(f"{tier}: untested row contains run evidence")
            continue
        if status not in ("passed", "failed"):
            errors.append(f"{tier}: unknown result status")
            continue
        if not all(nonempty(row.get(k)) for k in FIELDS) or not re.fullmatch(r"[0-9a-f]{40}", str(row.get("build_sha"))):
            errors.append(f"{tier}: missing device, build revision, date or result")
        try:
            datetime.date.fromisoformat(str(row.get("run_date")))
        except ValueError:
            errors.append(f"{tier}: invalid run date")
        selected = row.get("actions")
        if not isinstance(selected, list) or not selected or any(not isinstance(a, str) or a not in actions for a in selected):
            errors.append(f"{tier}: missing or unknown player actions")
        m = row.get("measurements")
        p95 = m.get("p95_frame_ms") if isinstance(m, dict) else None
        if not isinstance(m, dict) or not nonempty(m.get("thermal_note")):
            errors.append(f"{tier}: missing thermal note")
        if status == "passed" and (type(p95) not in (int, float) or not math.isfinite(p95) or p95 <= 0):
            errors.append(f"{tier}: claimed pass without measured frame timing")
        if status == "failed" and p95 is None and (not isinstance(m, dict) or not nonempty(m.get("timing_unavailable_reason"))):
            errors.append(f"{tier}: fail without timing must record why")
    return errors


if __name__ == "__main__":
    matrix = json.loads((ROOT / "docs/preproduction/device_matrix.json").read_text())
    failures = check_matrix(matrix)
    for error in failures:
        print(error, file=sys.stderr)
    if not failures:
        print(f"Device plan valid; {sum(row['status'] != 'untested' for row in matrix['devices'])} of {len(matrix['devices'])} physical tiers tested.")
    sys.exit(bool(failures))
