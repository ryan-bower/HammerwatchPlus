import importlib.util
import json
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("impacttips_coverage", Path(__file__).resolve().parents[1] / "tools/impacttips_coverage.py")
coverage = importlib.util.module_from_spec(spec)
spec.loader.exec_module(coverage)


def events():
    return [
        {"event": "begin", "schema": 2, "scope": "synthetic"},
        {"event": "entry", "kind": "class_skill", "id": "fire", "parent": "mage", "rank": 1, "type": 4, "links": [], "conditional": False, "classification": "unknown", "reason": "unknown", "partial": False, "packets": 0, "visited": 0},
        {"event": "end", "count": 1, "truncated": False},
    ]


class CoverageTest(unittest.TestCase):
    def test_log_and_summary(self):
        text = "\n".join("prefix [impactcoverage] " + json.dumps(e) for e in events())
        result = coverage.report(coverage.load(text))
        self.assertIn("blocked: 1", result)
        self.assertIn("mage", result)

    def test_rejects_missing_end_and_count(self):
        with self.assertRaises(ValueError):
            coverage.report(events()[:-1])
        data = events()
        data[-1]["count"] = 3
        with self.assertRaises(ValueError):
            coverage.report(data)

    def test_duplicates_and_invalid_classification(self):
        data = events()
        data.insert(2, data[1].copy())
        data[-1]["count"] = 2
        with self.assertRaises(ValueError):
            coverage.report(data)
        data = events()
        data[1]["classification"] = "supported"
        with self.assertRaises(ValueError):
            coverage.report(data)

    def test_truncation_rejected(self):
        data = events()
        data[-1]["truncated"] = True
        with self.assertRaisesRegex(ValueError, "truncated"):
            coverage.report(data)

    def test_schema_rejected(self):
        data = events()
        data[0]["schema"] = 1
        with self.assertRaisesRegex(ValueError, "schema"):
            coverage.report(data)

    def test_classification_counts_and_equipment_excluded(self):
        data = events()
        for index, (classification, partial) in enumerate((("damage", False), ("no_direct_damage", False), ("damage", True), ("conditional", False))):
            entry = data[1].copy()
            entry.update(id=f"skill{index}", classification=classification, partial=partial, packets=1 if classification == "damage" else 0)
            data.insert(-1, entry)
        equipment = data[1].copy()
        equipment.update(kind="base_equipment", id="weapon", parent="", rank=0, classification="unavailable", reason="base only")
        data.insert(-1, equipment)
        data[-1]["count"] = len(data) - 2
        result = coverage.report(data)
        self.assertIn("skill ranks: 5; modeled: 1, no_direct_damage: 1, partial: 2, blocked: 1", result)
        self.assertIn("damage: 2, no_direct_damage: 1, conditional: 1, unknown: 1", result)
        self.assertIn("Complete modeled numeric damage ranks: 1", result)
        self.assertIn("Numeric per-application availability: 2 damage rank contexts with packets; 2 distinct skill IDs", result)
        self.assertIn("base only", result)

    def test_empty_damage_and_no_direct_damage_are_not_numeric(self):
        data = events()
        data[1].update(classification="damage", reason="recognized", packets=0)
        no_damage = data[1].copy()
        no_damage.update(id="heal", classification="no_direct_damage", packets=1)
        data.insert(-1, no_damage)
        data[-1]["count"] = 2
        result = coverage.report(data)
        self.assertIn("modeled: 0, no_direct_damage: 1, partial: 0, blocked: 1", result)
        self.assertIn("Complete modeled numeric damage ranks: 0", result)
        self.assertIn("Numeric per-application availability: 0 damage rank contexts with packets; 0 distinct skill IDs", result)
        self.assertIn("recognized; damage classification has no packets", result)
        self.assertNotIn("verified:", result)

    def test_partial_numeric_inherited_contexts_count_distinct_ids(self):
        data = events()
        data[1].update(classification="damage", reason="trajectory context", partial=True, packets=1)
        inherited = data[1].copy()
        inherited.update(parent="wizard", reason="base context")
        data.insert(-1, inherited)
        other = data[1].copy()
        other.update(id="ice", rank=2)
        data.insert(-1, other)
        data[-1]["count"] = 3
        result = coverage.report(data)
        self.assertIn("partial: 3", result)
        self.assertIn("Complete modeled numeric damage ranks: 0", result)
        self.assertIn("Numeric per-application availability: 3 damage rank contexts with packets; 2 distinct skill IDs", result)
        self.assertIn("not gameplay verified or complete casts", result)
        self.assertIn("reason: trajectory context", result)
        self.assertIn("reason: base context", result)

    def test_unknown_and_conditional_packets_are_not_numeric_damage(self):
        data = events()
        data[1].update(packets=1)
        conditional = data[1].copy()
        conditional.update(id="ice", classification="conditional", packets=2)
        data.insert(-1, conditional)
        data[-1]["count"] = 2
        result = coverage.report(data)
        self.assertIn("Numeric per-application availability: 0 damage rank contexts with packets; 0 distinct skill IDs", result)
        self.assertIn("Complete modeled numeric damage ranks: 0", result)

    def test_unresolved_reasons_group_stable_keys(self):
        data = events()
        other = data[1].copy()
        other.update(id="ice", parent="wizard")
        data.insert(-1, other)
        data[-1]["count"] = 2
        result = coverage.report(data)
        self.assertIn("blocked: 2; reason: unknown", result)
        self.assertIn("('class_skill', 'mage', 'fire', 1)", result)
        self.assertIn("('class_skill', 'wizard', 'ice', 1)", result)

    def test_equipment_forecast_rejected(self):
        data = events()
        data[1].update(kind="base_equipment", rank=0, classification="damage")
        with self.assertRaisesRegex(ValueError, "metadata"):
            coverage.report(data)

    def test_class_linkage_distinguishes_same_skill_rank(self):
        data = events()
        other = data[1].copy()
        other["parent"] = "other-class"
        data.insert(-1, other)
        data[-1]["count"] = 2
        self.assertIn("skill ranks: 2", coverage.report(data))


if __name__ == "__main__":
    unittest.main()
