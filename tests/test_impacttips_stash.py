import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactStashChecks.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-stash-context.json"


def test_observes_native_window_and_identity_without_synthetic_hover():
    source = SOURCE.read_text()
    for token in ("GetCurrentWindow() is window", "CurrentTarget()", "target.m_item is item",
                  "actual.m_insightItem is item", "tip is HWP::ItemInsights::g_latest",
                  "stable >= 2", "StateUnchanged()", "remaining = 10000"):
        assert token in source
    assert "ShowTooltip()" not in source
    assert "window.m_input.GetCurrentInteractable()" in source
    assert "scroll.m_input.GetCurrentInteractable() is target" in source
    assert "GetLocalPlayerRecord() !is record" in source
    assert "record.actor !is player" in source
    assert 'print("[impactstash] FAIL window or target changed kind=" + kind)' in source
    assert "record.currStats.AttackPower != attackPower" in source
    assert "float(record.hp) != hp" in source
    assert "void Init()" in source


def test_state_and_bounded_targets():
    source = SOURCE.read_text()
    for token in ("stash.m_items", "record.equipped.m_items", "record.equipInventory.m_items",
                  "player.m_currSkillData", "damage-dealt-", "group.m_children.length() > 128",
                  "target.GetRect()", "vec2(int(point.x), int(point.y))", "[impactstash:context]"):
        assert token in source
    assert '"player-inventory"' in source
    assert "ItemWidgetType::StashPlayerInventory" in source


def test_scenario_has_three_required_real_hover_contexts():
    scenario = json.loads(SCENARIO.read_text())
    steps = scenario["steps"]
    assert scenario["fixture"] == "town-wizard-impacttips"
    assert sum(s.get("verb") == "stashput" for s in steps) == 3
    assert any(s.get("args") == ["dbg_show_stash"] for s in steps)
    assert any(s.get("args") == ["set-mode", "deposit-content"] for s in steps)
    patterns = "\n".join(s.get("pattern", "") for s in steps)
    assert "kind=town item=head_int_t1a completed=1" in patterns
    assert "kind=equipped item=mainhand_wand_fire_01 completed=2" in patterns
    assert "kind=inventory item=[A-Za-z0-9_]+ completed=3" in patterns
    assert "(?P<item>[A-Za-z0-9_]+)" in patterns
    assert sum(s.get("verb") == "pointer" for s in steps) == 5
    assert sum(s.get("verb") == "equip" for s in steps) == 2


def test_real_stash_comparison_uses_context_input_and_exact_panes():
    source = SOURCE.read_text()
    scenario = json.loads(SCENARIO.read_text())
    steps = scenario["steps"]
    assert sum(s.get("verb") == "stashput" for s in steps) == 3
    assert any(s.get("line") == "hwp impactstash prepare town mainhand" for s in steps)
    assert any(s.get("line") == "hwp impactstash compare" for s in steps)
    assert any(s.get("verb") == "hold" and s.get("args") == ["context", 0] for s in steps)
    assert any(s.get("name") == "stash-comparison-hover" for s in steps)
    assert "compare.m_tooltipHover.m_insightItem is item" in source
    assert "compare.m_tooltipMain.m_insightItem is main" in source
    assert "NativeTitle(compare.m_tooltipHover, item)" in source
    assert "HWP::ItemInsights::Fits(compare, 0, width)" in source
    assert "CreateCompareItemTooltip" not in source
    assert "BuildCompareItemTooltip" not in source


def test_empty_match_and_second_tab_are_bounded_real_contexts():
    source = SOURCE.read_text()
    steps = json.loads(SCENARIO.read_text())["steps"]
    patterns = "\n".join(s.get("pattern", "") for s in steps)
    assert "comparison_kind=empty-match-fallback comparisons=1" in patterns
    assert "item=mainhand_wand_fire_01 comparisons=2" in patterns
    assert "item=offhand_tome_fire_01 completed=5 tab=1" in patterns
    assert sum(s.get("verb") == "hold" and s.get("args") == ["context", 0] for s in steps) == 2
    assert any(s.get("args") == ["button", "right"] for s in steps)
    assert sum(s.get("verb") == "stash" for s in steps) == 2
    assert {"stash-empty-match-hover", "stash-tab-two-hover"} <= {s.get("name") for s in steps}
    for token in ("EquippedItemsSlots::Head] is null", 'Text("unsupported_short")',
                  "NativeTitle(single, item)", "single.m_insightItem is item",
                  "text.findFirst(expected) >= 0", "window.m_tabIndex != tabIndex",
                  "window.m_townStash.m_tabs[i] !is tabs[i].tab", "tabs[i].items[j]",
                  "stash.m_items[i] is item"):
        assert token in source
