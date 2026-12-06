"""Source model for the native paired skill selection rules.

These tests do not exercise AngelScript or establish native tooltip coverage.
"""

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def select_skills(quality, base, modifiers):
    if quality == "epic" and base.get("epic") is not None:
        return base["epic"], base.get("epic_secondary")
    if base.get("primary") is not None:
        return base["primary"], base.get("secondary")
    for modifier in modifiers:
        if modifier.get("primary") is not None:
            return modifier["primary"], modifier.get("secondary")
    return None, None


def test_secondary_belongs_to_first_primary_modifier():
    assert select_skills("common", {}, [
        {"primary": "a"}, {"primary": "b", "secondary": "b2"},
    ]) == ("a", None)


def test_secondary_without_primary_is_not_selected():
    assert select_skills("common", {}, [{"secondary": "orphan"}]) == (None, None)


def test_epic_pair_does_not_fall_back_to_normal_secondary():
    assert select_skills("epic", {
        "primary": "a", "secondary": "a2", "epic": "e",
    }, []) == ("e", None)


def test_base_pair_precedes_modifier_pair():
    assert select_skills("common", {"primary": "a", "secondary": "a2"}, [
        {"primary": "b", "secondary": "b2"},
    ]) == ("a", "a2")


def test_epic_without_epic_primary_uses_normal_pair():
    assert select_skills("epic", {"primary": "a", "secondary": "a2", "epic_secondary": "orphan"}, []) == ("a", "a2")


def test_scenario_sets_up_before_snapshot_and_observes_real_hover():
    scenario = json.loads((ROOT / "gamelab/scenarios/impacttips-secondary-skill.json").read_text())
    steps = scenario["steps"]
    equip = next(i for i, step in enumerate(steps) if step.get("verb") == "equip")
    baseline = next(i for i, step in enumerate(steps) if step.get("line") == "hwp impactsecondary equipped")
    hover = next(i for i, step in enumerate(steps) if step.get("verb") == "pointer")
    tooltip = next(i for i, step in enumerate(steps) if step.get("line") == "hwp impactsecondary tooltip")
    assert steps[equip]["args"] == ["twohanded_shortbow_01", "common", 1]
    assert equip < baseline < hover < tooltip


def test_native_observer_inspects_window_tooltip_and_title_blocks():
    source = (ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactSecondarySkillChecks.as").read_text()
    assert "gm.m_windowManager.m_tooltip" in source
    assert "cast<ScalableBlocks::SkillBlock>" in source
    assert "m_equipmentSource !is equippedItem" in source
    assert "CreateItemTooltip(" not in source
