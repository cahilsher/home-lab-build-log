#!/usr/bin/env python3
"""Compare two Prowler CSV scans and write a summary that holds no account details.

    python3 compare_prowler.py before.csv after.csv --out summary/

Reads files only. Needs no packages and never contacts AWS.
Writes comparison.json, and comparison.md for people. Both leave out account IDs,
ARNs and resource names. Exit code 0 = compared, 2 = the scans can't be compared.
"""
import argparse
import csv
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

NEEDED = {"CHECK_ID", "CHECK_TITLE", "STATUS", "SEVERITY", "RESOURCE_UID", "REGION",
          "PROWLER_VERSION", "ACCOUNT_UID"}
SEVERITIES = ["critical", "high", "medium", "low", "informational"]


class ScanError(Exception):
    pass


def load(path):
    csv.field_size_limit(10_000_000)
    with open(path, newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle, delimiter=";")
        missing = NEEDED - set(reader.fieldnames or [])
        if missing:
            raise ScanError(f"{path}: not a Prowler CSV, missing {', '.join(sorted(missing))}")
        rows = list(reader)
    if not rows:
        raise ScanError(f"{path}: the scan is empty")
    return rows


def one_value(rows, column, path):
    values = {row[column] for row in rows}
    if len(values) != 1:
        raise ScanError(f"{path}: expected one {column}, found {len(values)}")
    return values.pop()


def by_check(rows):
    """A check fails if any resource fails it. MANUAL and muted rows are not a pass."""
    checks = defaultdict(lambda: {"statuses": Counter(), "title": "", "severity": ""})
    for row in rows:
        entry = checks[row["CHECK_ID"]]
        muted = row.get("MUTED", "").strip().lower() == "true"
        entry["statuses"]["MUTED" if muted else row["STATUS"].upper()] += 1
        entry["title"] = row["CHECK_TITLE"]
        entry["severity"] = row["SEVERITY"].lower()
    for entry in checks.values():
        found = entry["statuses"]
        entry["result"] = next((s for s in ("FAIL", "MUTED", "MANUAL", "PASS") if found[s]), "OTHER")
    return dict(checks)


def compare(before_path, after_path):
    before_rows, after_rows = load(before_path), load(after_path)
    for column, label in (("ACCOUNT_UID", "account"), ("PROWLER_VERSION", "Prowler version")):
        if one_value(before_rows, column, before_path) != one_value(after_rows, column, after_path):
            raise ScanError(f"The two scans used a different {label}, so the numbers can't be compared")

    before, after = by_check(before_rows), by_check(after_rows)
    groups = {"fixed": [], "got_worse": [], "newly_applies": [], "still_failing": [], "no_longer_reported": []}
    for check in sorted(set(before) | set(after)):
        old = before.get(check, {}).get("result")
        new = after.get(check, {}).get("result")
        info = after.get(check) or before[check]
        item = {"check": check, "title": info["title"], "severity": info["severity"]}
        if old == "FAIL" and new == "PASS":
            groups["fixed"].append(item)
        elif old == "FAIL" and new == "FAIL":
            groups["still_failing"].append(item)
        elif new == "FAIL" and old is None:
            # Adding something, such as a log bucket, brings its own checks with it.
            groups["newly_applies"].append(item)
        elif new == "FAIL":
            groups["got_worse"].append(item)
        elif old == "FAIL":
            # Missing, manual or muted. Never counted as fixed.
            groups["no_longer_reported"].append({**item, "now": new or "missing"})
    order = {name: i for i, name in enumerate(SEVERITIES)}
    for items in groups.values():
        items.sort(key=lambda i: (order.get(i["severity"], 99), i["check"]))

    # The fair headline: only checks that gave a pass or fail in both scans.
    judged = [c for c in before if before[c]["result"] in ("PASS", "FAIL")
              and after.get(c, {}).get("result") in ("PASS", "FAIL")]
    same_checks = {"checks": len(judged),
                   "failing_before": sum(before[c]["result"] == "FAIL" for c in judged),
                   "failing_after": sum(after[c]["result"] == "FAIL" for c in judged)}

    def totals(checks):
        results = Counter(entry["result"] for entry in checks.values())
        failing = Counter(e["severity"] for e in checks.values() if e["result"] == "FAIL")
        return {"checks_with_results": len(checks), "pass": results["PASS"], "fail": results["FAIL"],
                "manual": results["MANUAL"], "muted": results["MUTED"],
                "failing_by_severity": {s: failing[s] for s in SEVERITIES}}

    regions = [sorted({r["REGION"] for r in rows}) for rows in (before_rows, after_rows)]
    warnings = []
    if regions[0] != regions[1]:
        warnings.append("The scans reported different regions. Check that both used the same settings.")
    if groups["no_longer_reported"]:
        warnings.append("Some earlier failures are no longer reported as pass or fail. They are not counted as fixed.")
    return {"prowler_version": before_rows[0]["PROWLER_VERSION"], "same_checks": same_checks,
            "before": totals(before), "after": totals(after),
            "warnings": warnings, **groups}


def to_markdown(result):
    b, a, same = result["before"], result["after"], result["same_checks"]
    lines = ["# AWS baseline, before and after", "",
             f"Scanned with Prowler {result['prowler_version']}. Counted by check, not by resource.", "",
             "| Checks judged in both scans | Before | After |", "|---|---|---|",
             f"| Failing, out of {same['checks']} | **{same['failing_before']}** | **{same['failing_after']}** |", "",
             "| Every failing check | Before | After |", "|---|---|---|"]
    lines += [f"| {s.capitalize()} | {b['failing_by_severity'][s]} | {a['failing_by_severity'][s]} |" for s in SEVERITIES]
    lines += [f"| **All** | **{b['fail']}** | **{a['fail']}** |", ""]
    lines += [f"> {warning}" for warning in result["warnings"]]
    for key, heading in (("fixed", "Fixed"), ("got_worse", "Got worse"),
                         ("newly_applies", "Newly applies, because something was added"),
                         ("still_failing", "Still failing, each needs a reason"),
                         ("no_longer_reported", "No longer reported, not counted as fixed")):
        lines += ["", f"## {heading} ({len(result[key])})", ""]
        lines += [f"- **{i['severity']}** {i['title']} (`{i['check']}`)" for i in result[key]] or ["None."]
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--out", type=Path, default=Path("."))
    options = parser.parse_args()
    try:
        result = compare(options.before, options.after)
    except (ScanError, OSError, UnicodeDecodeError) as error:
        print(f"Stopped: {error}", file=sys.stderr)
        return 2
    options.out.mkdir(parents=True, exist_ok=True)
    (options.out / "comparison.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    (options.out / "comparison.md").write_text(to_markdown(result), encoding="utf-8")
    same = result["same_checks"]
    print(f"Same {same['checks']} checks: {same['failing_before']} failing before, {same['failing_after']} after. "
          f"Fixed {len(result['fixed'])}, got worse {len(result['got_worse'])}, "
          f"newly applies {len(result['newly_applies'])}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
