#!/usr/bin/env python3
"""Validate an impactcoverage log export and report its unresolved definitions."""

import argparse
import collections
import json
import sys
from pathlib import Path

PREFIX = "[impactcoverage] "
KINDS = {"class", "class_skill", "modifier_skill", "item_skill", "item_player_skill", "base_equipment", "unique_equipment"}
CLASSIFICATIONS = {"unknown", "damage", "no_direct_damage", "conditional", "unavailable"}
SKILLS = {"class_skill", "modifier_skill", "item_player_skill"}


def load(text):
    events = []
    for line in text.splitlines():
        if PREFIX in line:
            events.append(json.loads(line.split(PREFIX, 1)[1]))
    if not events:
        data = json.loads(text)
        events = data if isinstance(data, list) else data["events"]
    return events


def report(events):
    if len(events) < 2 or events[0].get("event") != "begin" or events[-1].get("event") != "end":
        raise ValueError("expected exactly one complete begin/entry/end export")
    begin, end = events[0], events[-1]
    if type(begin.get("schema")) is not int or begin["schema"] != 2 or not isinstance(begin.get("scope"), str) or not begin["scope"]:
        raise ValueError("unsupported schema or missing scope")
    entries = events[1:-1]
    if type(end.get("count")) is not int or end["count"] != len(entries) or type(end.get("truncated")) is not bool:
        raise ValueError("invalid export count or truncation flag")
    if end["truncated"]:
        raise ValueError("truncated export; inventory incomplete")
    keys = set()
    counts = collections.Counter()
    classifications = collections.Counter()
    numeric_rank_contexts = 0
    numeric_skill_ids = set()
    unresolved = collections.defaultdict(list)
    for entry in entries:
        if entry.get("event") != "entry" or entry.get("kind") not in KINDS:
            raise ValueError("invalid entry kind or event")
        if not isinstance(entry.get("id"), str) or not entry["id"] or not isinstance(entry.get("parent"), str):
            raise ValueError("empty or invalid stable key")
        if type(entry.get("rank")) is not int or entry["rank"] < 0 or type(entry.get("type")) is not int:
            raise ValueError("invalid rank or type")
        if type(entry.get("conditional")) is not bool or not isinstance(entry.get("links"), list) or any(not isinstance(x, str) for x in entry["links"]):
            raise ValueError("invalid conditional or links")
        classification = entry.get("classification")
        if classification not in CLASSIFICATIONS or not isinstance(entry.get("reason"), str):
            raise ValueError("invalid classification or missing reason")
        if type(entry.get("partial")) is not bool or any(type(entry.get(k)) is not int or entry[k] < 0 for k in ("packets", "visited")):
            raise ValueError("invalid preview metadata")
        is_skill = entry["kind"] in SKILLS
        if (not is_skill or entry["rank"] == 0) and classification != "unavailable":
            raise ValueError("metadata entry cannot claim a skill forecast")
        if is_skill and entry["rank"] > 0 and classification == "unavailable":
            raise ValueError("rank entry requires a preview classification")
        if classification == "unavailable" and (entry["packets"] or entry["visited"] or entry["partial"]):
            raise ValueError("unavailable preview has preview data")
        key = (entry["kind"], entry["parent"], entry["id"], entry["rank"])
        if key in keys:
            raise ValueError(f"duplicate stable key: {key}")
        keys.add(key)
        if is_skill and entry["rank"] > 0:
            classifications[classification] += 1
            if classification == "damage" and entry["packets"] > 0:
                numeric_rank_contexts += 1
                numeric_skill_ids.add(entry["id"])
            state = ("blocked" if classification == "unknown" else
                     "partial" if classification == "conditional" or entry["partial"] else
                     "no_direct_damage" if classification == "no_direct_damage" else
                     "blocked" if entry["packets"] == 0 else "modeled")
            counts[state] += 1
        else:
            state = "metadata only"
        if state not in ("modeled", "no_direct_damage"):
            reason = entry["reason"] or "(no reason supplied)"
            if is_skill and entry["rank"] > 0 and classification == "damage" and not entry["packets"]:
                reason = f"{reason}; damage classification has no packets"
            unresolved[(state, reason)].append(key)
    lines = [f"Scope: {begin['scope']}", f"Entries: {len(entries)}; skill ranks: {sum(counts.values())}; " + ", ".join(f"{s}: {counts[s]}" for s in ("modeled", "no_direct_damage", "partial", "blocked"))]
    lines.append("Skill classifications: " + ", ".join(f"{s}: {classifications[s]}" for s in ("damage", "no_direct_damage", "conditional", "unknown")))
    lines.append(f"Complete modeled numeric damage ranks: {counts['modeled']} (damage classification with packets, not partial)")
    lines.append(f"Numeric per-application availability: {numeric_rank_contexts} damage rank contexts with packets; {len(numeric_skill_ids)} distinct skill IDs (not gameplay verified or complete casts; rank contexts may include inherited duplicates)")
    lines.append("Export: complete, not truncated; scope as stated by exporter")
    lines.append("Limitations: modeled results have no gameplay effect oracle; registry loading is not verified; no action/effect families or equipment forecasts; conditional flags do not evaluate availability.")
    for (state, reason), group in sorted(unresolved.items()):
        lines.append(f"{state}: {len(group)}; reason: {reason}")
        lines.extend(f"  {key}" for key in sorted(group))
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="game log or JSON event array")
    args = parser.parse_args()
    try:
        print(report(load(args.input.read_text(encoding="utf-8"))))
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"invalid inventory: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
