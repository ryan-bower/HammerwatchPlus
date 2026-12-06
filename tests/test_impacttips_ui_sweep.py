import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactUiSweep.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-ui-sweep.json"


def test_observes_live_widgets_and_window_tooltip():
    source = SOURCE.read_text()
    assert "GetCurrentWindow() is menu" in source
    assert "scroll.m_input.GetCurrentInteractable() is target" in source
    assert "gm.m_windowManager.m_tooltip" in source
    assert "target.m_item is item" in source
    assert "stable >= 2" in source
    assert "StateUnchanged()" in source
    assert "CreateCompareItemTooltip" not in source
    assert "ShowTooltip(" not in source


def test_setup_precedes_observation_and_context_is_real():
    scenario = json.loads(SCENARIO.read_text())
    steps = scenario["steps"]
    equips = [i for i, step in enumerate(steps) if step.get("verb") == "equip"]
    first_prepare = next(i for i, step in enumerate(steps) if step.get("line") == "hwp impactui prepare equipped")
    assert len(equips) == 10 and max(equips) < first_prepare
    assert any(step.get("verb") == "hold" and step.get("args") == ["context", 0] for step in steps)
    assert any("comparison PASS" in step.get("pattern", "") for step in steps)
    assert all(step.get("settle") is False for step in steps if step["do"] == "shot")


def test_breadcrumbs_are_bounded_and_precede_risky_operations():
    source = SOURCE.read_text()
    command = source.split("void Command(array<string>@ args)", 1)[1]
    assert command.lstrip().startswith('{\n\t\tStageEntry();')
    for marker, operation in [
        ('Stage("tab-lookup")', 'menu.m_tabSystem.GetCurrentTab()'),
        ('Stage("group-lookup")', 'tab.m_widget.GetWidgetById("equipment")'),
        ('Stage("group-visibility-before")', 'bool groupVisible = group.m_visible'),
        ('Stage("group-count")', 'group.m_children.length()'),
        ('Stage("child-before-cast index=" + i)', 'cast<EquipmentItemWidget>(group.m_children[i])'),
        ('Stage("child-before-slot index=" + i)', 'gear.GetSlot()'),
        ('Stage("snapshot")', 'equipped = record.equipped.m_items'),
        ('Stage("describe")', 'provider.Describe(item, record)'),
        ('Stage("native-baseline-call")', 'Item::BuildItemTooltip('),
        ('Stage("native-baseline-cleanup")', 'baseline.Cleanup()'),
        ('Stage("point")', 'point = (menu.m_origin'),
    ]:
        assert command.index(marker) < command.index(operation)
    assert 'Stage("host-attached")' in command
    group = command.split('Stage("group-lookup")', 1)[1].split('Stage("group-count")', 1)[0]
    assert 'tab.m_equipmentWidget' not in group
    assert 'tab.m_equipmentInventoryWidget' not in group
    assert 'tab.m_widget.GetWidgetById("equipment-inventory")' in group
    assert group.index('if (group is null)') < group.index('group.m_visible')
    assert group.index('GetWidgetById("equipment-inventory")') < group.index('Stage("group-lookup-result=')
    assert group.index('group.m_visible') < group.index('Stage("group-visibility-after=')
    assert 'if (i < 8) Stage("child-before-cast' in command
    assert 'if (i < 8) Stage("child-before-slot' in command
    assert 'stageSessionCount >= 1023 || stageCommandCount >= 47' in source
    assert 'stageSessionCount >= 1024' in source
    assert '[impactui:stage] FAIL breadcrumb cap reached' in source


def test_breadcrumb_capacity_and_matrix_failure_guard():
    # Entry through group count, two per child, and snapshot through host attachment.
    worst_prepare = 12 + 2 * 7 + 6
    command_limit = 47
    session_limit = 1023
    assert worst_prepare <= command_limit
    assert 13 * worst_prepare <= session_limit
    source = SOURCE.read_text()
    assert f'stageCommandCount >= {command_limit}' in source
    assert f'stageSessionCount >= {session_limit}' in source
    steps = json.loads(SCENARIO.read_text())["steps"]
    mark = next(i for i, step in enumerate(steps) if step.get("name") == "matrix-start")
    first_prepare = next(i for i, step in enumerate(steps) if step.get("line", "").startswith("hwp impactui prepare"))
    guard = next(i for i, step in enumerate(steps) if step.get("do") == "log_lacks" and step.get("since") == "matrix-start")
    assert mark < first_prepare < guard
    assert steps[guard]["pattern"] == r"\[impactui(?::stage)?\] (?:FAIL|TIMEOUT)"
    assert '" exercised_total=" + exercised' in source


def test_pixel_center_is_quantized_before_host_and_reply():
    source = SOURCE.read_text()
    command = source.split("void Command(array<string>@ args)", 1)[1]
    quantize = 'point = vec2(int(point.x), int(point.y));'
    assert command.index('point = (menu.m_origin') < command.index(quantize)
    assert command.index(quantize) < command.index('gm.m_widgetScriptHosts.insertLast(host)')
    assert command.index(quantize) < command.index('HWP::Commands::Reply("impactui READY "')
    for x, y in [(451.667, 115.0), (452.083, 229.583)]:
        writer = (int(x), int(y))
        logged = (int(writer[0]), int(writer[1]))
        assert writer == logged


def test_visible_slot_matrix_and_comparisons():
    steps = json.loads(SCENARIO.read_text())["steps"]
    lines = [step.get("line", "") for step in steps]
    for slot in ("offhand", "head", "chest", "feet", "hands", "back"):
        assert f"hwp impactui prepare equipped {slot}" in lines
    for slot in ("head", "offhand"):
        assert f"hwp impactui prepare inventory {slot}" in lines
        assert any(f"comparison PASS slot={slot}" in step.get("pattern", "") for step in steps)
    assert lines.count("hwp impactui compare") == 3
    assert sum(step["expect"].get("posKept") is True for step in steps if isinstance(step.get("expect"), dict)) == 10


def test_enumeration_excludes_empty_clipped_and_mirrored_items():
    source = SOURCE.read_text()
    assert 'args.length() == 3 ? args[2] : "mainhand"' in source
    assert 'tab.m_widget.GetWidgetById("inventory-scroll")' in source
    assert 'r.y + r.w <= viewport.m_origin.y + viewport.m_height' in source
    assert 'slot.m_id == "offhand" && slot.m_mirroredIcon' in source
    assert 'gear is null) empty++' in source
    assert 'else if (duplicate) mirrored++' in source
    assert 'else if (!visible) unavailable++' in source
    assert 'gearSlot == requested' in source
    assert 'target unavailable slot=' in source
    assert 'record.equipped.m_items[slot]' in source
    assert 'expected.isEmpty() ||' in source
