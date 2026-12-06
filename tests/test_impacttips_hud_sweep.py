import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactHudSweep.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-hud-sweep.json"


def test_overlay_observer_and_state_guards():
    source = SCRIPT.read_text()
    assert "cast<HWPImpactSkillHUD>" in source
    assert "overlay.m_hovered is skill" in source
    assert "overlay.m_tip !is null" in source
    assert "HWP::ImpactTips::SkillText(skill, record)" in source
    assert "SetTooltip(" not in source
    assert "visited >= 32" in source
    assert "stable >= 2" in source
    assert "remaining = 10000" in source
    assert "record.hp != hp || record.mana != mana" in source
    assert "passive=" in source and "unavailable=" in source
    assert "SetItemSkillProvider(null)" in source
    assert "SetItemSkillProvider(itemProvider)" in source


def test_scenario_checks_real_pointer_and_each_target():
    scenario = json.loads(SCENARIO.read_text())
    steps = scenario["steps"]
    targets = {"fireball", "wiz_magic_missiles", "main-hand-slot", "off-hand-slot"}
    commands = {s["line"].split()[-1] for s in steps if s["do"] == "console"}
    assert commands == targets
    pointers = [s for s in steps if s.get("verb") == "pointer"]
    assert len(pointers) == 4
    assert all(s["expect"] == {"ok": True, "posKept": True} for s in pointers)
    assert len([s for s in steps if s["do"] == "shot"]) == 4
    assert all(any("target=" + target in s.get("pattern", "") and "hover PASS" in s.get("pattern", "") for s in steps) for target in targets)
