import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactWeaponMenuChecks.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-weapon-menu.json"


def test_native_hover_and_panel_contract():
    source = SOURCE.read_text()
    for token in ('GetWidgetById("skill-list")', 'GetWidgetById("skill-icon")',
                  'GetWidgetById("skill-title")', 'GetWidgetById("skill-description")',
                  'scroll.m_input.GetCurrentInteractable() is target',
                  'gm.m_windowManager.m_tooltip is null', '!target.m_showTooltip',
                  'stable >= 2', 'icon.m_item is item', 'WidgetSkill(icon) is skill',
                  'StateUnchanged()', 'remaining = 10000', 'list.m_children.length() > 32'):
        assert token in source
    assert 'ShowSkillInfo(' not in source
    assert 'ShowTooltip(' not in source
    assert 'CreateSkillTooltip(' not in source
    assert 'GameLabImpactWeaponMenuChecks' in source


def test_scenario_real_hover_and_separate_cases():
    steps = json.loads(SCENARIO.read_text())["steps"]
    equips = [i for i, s in enumerate(steps) if s.get("verb") == "equip"]
    menu = next(i for i, s in enumerate(steps) if s.get("verb") == "menu")
    assert len(equips) == 2 and max(equips) < menu
    assert steps[menu]["args"] == ["mods"]
    for kind in ("mainhand", "offhand"):
        prepare = next(i for i, s in enumerate(steps) if s.get("line") == f"hwp impactweaponmenu prepare {kind}")
        hover = next(i for i, s in enumerate(steps) if f"hover PASS native_popup_disabled kind={kind}" in s.get("pattern", ""))
        panel = next(i for i, s in enumerate(steps) if s.get("expect") == f"impactweaponmenu panel PASS kind={kind}")
        assert menu < prepare < hover < panel
        assert any(s.get("verb") == "pointer" and s["args"][-1] == "move"
                   and s["expect"].get("posKept") is True for s in steps[prepare:hover])
        assert steps[panel + 1]["do"] == "shot"
    assert any(s.get("do") == "log_lacks" for s in steps)
    assert not any(s.get("verb") == "pointer" and s["args"][-1] == "click" for s in steps)


def test_native_gui_skill_list_is_hover_driven():
    import xml.etree.ElementTree as ET

    gui = (ROOT / "gamecode/sdk/hoh2/gui/playermenu/modifications.gui").read_text()
    # Parse only the skill list: unrelated native GUI nodes have duplicate attributes.
    fragment = gui[gui.index('<group id="skill-list"'):]
    fragment = fragment[:fragment.index('</group>') + len('</group>')]
    skill_list = ET.fromstring(fragment)
    for widget in list(skill_list)[:2]:
        assert widget.tag == "skill"
        assert widget.get("func-hover") == "show-skill"
        assert widget.get("func") is None
