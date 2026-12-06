"""Offline arithmetic and integration contracts; not an AngelScript/native UI test."""
import json
import math
import re
from pathlib import Path
import xml.etree.ElementTree as ET

import pytest

ROOT = Path(__file__).resolve().parents[1]
MODULE = ROOT / "mods/impacttips"
SOURCE = (MODULE / "scripts/HWP/ImpactTips/ImpactTips.as").read_text()
HUD = (MODULE / "scripts/HWP/ImpactTips/SkillHUD.as").read_text()
LIB = (ROOT / "mods/hwplib/scripts/HWP/Core/ItemInsights.as").read_text()
INSPECTOR = (MODULE / "scripts/HWP/ImpactTips/Inspector.as").read_text()
HITS = (MODULE / "scripts/HWP/ImpactTips/HitDamage.as").read_text()
DEFINITION = (MODULE / "scripts/HWP/ImpactTips/DefinitionDamage.as").read_text()


def test_hud_uses_widget_visibility_property_not_interactable_method():
    assert "!widget.m_visible" in HUD
    assert "widget.Visible()" not in HUD


def test_native_checks_remain_lab_only_and_label_seeded_counter_evidence():
    harness = ROOT / "mods/gamelab-impacttips"
    metadata = json.loads((harness / "module.json").read_text())
    assert metadata["gamelab"] is True
    assert metadata["requires"] == ["impacttips"]
    assert '"gamelab-impacttips"' not in (ROOT / "packages.json").read_text()
    scenario = json.loads((ROOT / "gamelab/scenarios/impacttips-native-checks.json").read_text())
    assert "Forced-state" in scenario["about"]
    assert "not ordinary combat" in scenario["about"]


def test_universal_context_baseline_is_lab_only_and_identifies_its_limits():
    harness = ROOT / "mods/gamelab-impacttips"
    checks = (harness / "scripts/GameLab/ImpactTipsChecks.as").read_text()
    assert "GameLabImpactCoverage::Init();" in checks
    scenario = json.loads((ROOT / "gamelab/scenarios/impacttips-universal-contexts.json").read_text())
    assert scenario["fixture"] == "town-wizard-impacttips"
    assert scenario["mods"] == ["gamelab-impacttips"]
    assert "does not verify every skill" in scenario["about"]
    commands = [step.get("line") for step in scenario["steps"]]
    for command in ("hwp impactcoverage", "hwp impactcheck", "hwp impacthits", "hwp impactranks", "hwp impactweapon",
                    "hwp impacthoverpoint fireball", "hwp impacthovercheck fireball"):
        assert command in commands
    assert any(step.get("verb") == "pointer" for step in scenario["steps"])
    for call in ("CreateSkillTooltip(params, skill)", "CreateSkillTooltip(params, skill, 1, true, false)",
                 "CreateSkillTooltip(record, def, false)", "CreateItemTooltip(params, item, 0, 1, true)",
                 "HWP::SkillInsights::Set(null)", "HWP::SkillInsights::Set(provider)",
                 "HWP::ItemInsights::Set(null)", "HWP::ItemInsights::Set(provider)"):
        assert call in checks


def power_change(current, direct, active):
    before = 200 + current
    after = before + (-direct if active else direct)
    return None if before <= 0 or after <= 0 else (after / before - 1) * 100


@pytest.mark.parametrize("current,direct,active,expected", [
    (0, 20, False, 10),
    (200, 40, False, 10),
    (600, 40, False, 5),
    (20, 20, True, -100 / 11),
    (100, 40, True, -100 * 40 / 300),
    (0, -20, False, -10),
    (0, -20, True, 10),
    (-200, 20, False, None),
    (0, 200, True, None),
])
def test_power_term_examples(current, direct, active, expected):
    # Bind this small model to the source expression; it does not execute AS.
    assert "float before = Tweak::DamagePowerDivisor + current;" in SOURCE
    assert "float after = before + (active ? -direct : direct);" in SOURCE
    assert "percent = (after / before - 1) * 100;" in SOURCE
    assert "if (before <= 0 || after <= 0)" in SOURCE
    actual = power_change(current, direct, active)
    assert actual is None if expected is None else actual == pytest.approx(expected)


def test_language_is_native_xml_and_all_fixed_keys_exist():
    tree = ET.fromstring((MODULE / "res/language/english/hwp_impacttips.lang").read_text())
    assert tree.tag == "lang"
    keys = {node.attrib["name"]: node.text or "" for node in tree}
    assert len(keys) == len(tree)
    for key in re.findall(r'Text\("([a-z_]+)"\)', SOURCE + HUD + INSPECTOR + HITS):
        assert f"hwp.impacttips.{key}" in keys
    for key in re.findall(r'"(hit_[a-z_]+)"', HITS):
        assert f"hwp.impacttips.{key}" in keys
    for key in re.findall(r'"\.hwp\.impacttips\.([a-z_]+)"', SOURCE):
        assert f"hwp.impacttips.{key}" in keys
    assert "%change%%" in keys["hwp.impacttips.remove"]
    assert "not a hit prediction or DPS" in keys["hwp.impacttips.record_scope"]
    assert "not guaranteed DPS" in keys["hwp.impacttips.cooldown_scope"]


def test_opt_out_and_package_dependency():
    config = json.loads((MODULE / "module.json").read_text())
    assert config["requires"] == ["hwplib"]
    assert config["config"]["scope"] == "local"
    assert config["config"]["toggle"] == "impacttips.enabled"
    packages = json.loads((ROOT / "packages.json").read_text())["packages"]
    assert [p["id"] for p in packages if "impacttips" in p["mods"]] == ["qol"]
    assert "!g_provider.Enabled()" in LIB
    assert "!HWP::ImpactTips::Enabled()" in HUD
    assert "gm.m_windowManager.CloseTooltip()" in SOURCE


def test_display_does_not_simulate_equipping_or_modify_the_record():
    for operation in (".Equip(", ".Unequip(", ".BuildStats(", ".RefreshModifiers(", "Stats::Add("):
        assert operation not in SOURCE + HUD + LIB + INSPECTOR + HITS + DEFINITION
    assert 'record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId))' in SOURCE
    assert "record.actor !is skill.m_owner" in SOURCE
    assert "record !is GetLocalPlayerRecord()" in HUD
    assert "trinket.GetModifiers(record)" in SOURCE  # attuned alternate, not both versions
    assert "record.trinketInventory.HasItem(trinket)" in SOURCE


def test_conversions_and_conditionals_do_not_get_flat_power_estimates():
    # GetModifiers() returns the dynamic ModifierList, not the stat collection.
    assert "PlayerModifierCollection@ collection = record.modifiers;" in SOURCE
    for kind in ("ConvertStat", "ConvertStatExpression", "StatBasedBonus", "StatBasedMulBonus"):
        assert SOURCE.count(f"cast<Modifiers::{kind}>") == 2  # current build and candidate item
    assert "power.m_conditionals.isEmpty()" in SOURCE
    assert "!conversions && PowerChange" in SOURCE
    assert 'Text("partial")' in SOURCE


def test_append_preserves_native_blocks_and_compare_type():
    assert "cast<CompareItemTooltip>(tooltip)" in LIB
    assert "comparison.m_tooltipHover" in LIB
    assert "return tooltip;" in LIB
    assert "block.SetWidth(tip.m_width" in LIB
    assert "tip.m_blocks.m_blocks.insertLast(block)" in LIB
    assert "tip.m_height += height" in LIB
    assert "tip.Initialize(" not in LIB
    assert "tip.Cleanup(" not in LIB
    for path in ("GUI/Widgets/EquipmentItemWidget.as", "GUI/PlayerMenu/Character.as", "GUI/PlayerStashWindow.as"):
        assert "HWP::ItemInsights::Decorate(" in (ROOT / "mods/hwplib/scripts" / path).read_text()


def test_hud_refreshes_live_values_without_retaining_record_or_damage_events():
    assert "m_refresh = 250;" in HUD
    assert "GetCurrentWindow() !is null" in HUD
    assert "component.m_scale" in HUD
    assert "m_tip.Cleanup()" in HUD
    assert "depth > 16" in HUD
    assert "PlayerRecord@ m_" not in HUD
    assert "void Summary(array<string>@ args)" in SOURCE
    assert "HWP::Commands::Reply(" in SOURCE


def test_hit_preview_precedes_town_run_counter_suppression():
    assert SOURCE.index("text += HitDamageText(skill, record);") < SOURCE.index("if (g_inTown)")
    assert 'HWP::ImpactTips::SkillText(skill, record)' in HUD
    assert 'HWP::ImpactTips::SkillText(m_skills[m_entry], m_record)' in INSPECTOR


def test_hit_preview_never_runs_combat_or_spawns_units():
    for operation in (".DamageActor(", ".DoAction(", ".Apply(", ".Produce(", "randf(", "randi(", "roll_chance(", "Stats::Add("):
        assert operation not in HITS
    assert 'type != "Damage" && type != "PlayerDamage" && type != "StatBasedDamage"' in HITS
    assert "array<SValue@> previous = player.m_currSkillData;" in HITS
    assert HITS.index("player.PrepareSkillFetchData(") < HITS.index("player.m_currSkillData = previous;")
    assert "depth > 4" in HITS
    assert "depth > 8" in HITS
    assert "damage.length() >= 12" in HITS


@pytest.mark.parametrize("physical,fire,power,mul,physical_mul,expected", [
    (23, 7, 0, 1, 1, 30),
    (23, 7, 200, 1, 1, 60),
    (23, 7, 200, 1, 1.5, 83),
    (0, 80, 20, 1, 1, 88),
    (0, 80, 100, 1.25, 1, 150),
    (1, 0, 0, 0.1, 1, 1),
    (0, 0, 0, 1, 1, 0),
])
def test_noncrit_hit_model_rounds_each_channel(physical, fire, power, mul, physical_mul, expected):
    # Offline model, bound to the source. Native checks compare DamageActor separately.
    def rounded(value):
        return max(1, math.floor(value + 0.5)) if value > 0 else 0
    scale = (200 + power) / 200 * mul
    assert rounded(physical * scale * physical_mul) + rounded(fire * scale) == expected
    for element in ("Physical", "Fire", "Ice", "Lightning", "Poison", "Pure"):
        assert f"damage_round(info.{element}Damage * mul * stats.{element}DamageMul)" in HITS
    constructor = HITS.split("HitDamagePreview(PlayerBase@ owner, Skills::Skill@ source)", 1)[1].split("HitDamagePreview(", 1)[0]
    for assignment in ("sourceType = source.m_type;", "sourceId = source.m_skillId;",
                       "sourceMultiplier = source.m_modDamageMul;"):
        assert assignment in constructor
    assert "player.m_buffs.DamageMul() * stats.DamageMul * sourceMultiplier" in HITS


def test_hit_damage_is_per_application_and_not_a_cast_or_dps_total():
    language = (MODULE / "res/language/english/hwp_impacttips.lang").read_text()
    for qualifier in ("Non-critical", "before defenses", "procs and extra hits excluded", "Other damage effects may apply"):
        assert qualifier in language
    assert "effect.m_dot ? \"hit_tick\" : label" in HITS
    assert 'RawEffects(params, "hit-", "hit_projectile", 0)' in HITS
    assert 'RawEffects(params, "destroyed-", "hit_destroyed", 0)' in HITS


def test_nova_action_uses_projectile_preview():
    actions = HITS.split("void Actions(", 1)[1].split("void Read()", 1)[0]
    assert "auto nova = cast<Nova>(entry.m_action);" in actions
    assert re.search(r'else if \(nova !is null && type == "Nova"\)\s+Projectile\(nova\.m_projectile\);', actions)


def test_explosion_and_charge_branches_mark_conditional_omissions():
    read = HITS.split("void Read()", 1)[1].split("string HitDamageText(", 1)[0]
    assert re.search(r'else if \(explosion !is null\)\s*\{\s*'
                     r'Effects\(explosion\.m_effectList, "hit_explosion"\);\s*'
                     r'Omit\("explosion intensity depends on distance", true\);\s*\}', read)
    assert re.search(r'else if \(charge !is null\)\s*\{\s*'
                     r'Effects\(charge\.m_effects, "hit_direct"\);\s*'
                     r'Omit\("charge collision and finish effects are not fully included", true\);\s*\}', read)

    preview = DEFINITION.split("HitDamagePreview@ DefinitionPreview(", 1)[1].split("string DefinitionDamageText(", 1)[0]
    assert re.search(r'else if \(type == "Skills::Explode" \|\| type == "Skills::Charge"\)\s*\{\s*'
                     r'DefinitionEffects\(result, params, "", type == "Skills::Explode" \? "hit_explosion" : "hit_direct"\);\s*'
                     r'if \(type == "Skills::Charge"\)\s*\{\s*'
                     r'DefinitionEffects\(result, params, "hit-", "hit_direct"\);\s*'
                     r'result\.Omit\("charge collision and finish effects are not fully included", true\);\s*\}\s*'
                     r'else\s*result\.Omit\("explosion intensity depends on distance", true\);\s*\}', preview)


@pytest.mark.parametrize("modifier,neutral", [
    ({"enemy-dmg": 1.0}, True),
    ({"enemy-dmg": 2.0}, False),
    ({"enemy-dmg": 1.0, "intensity-mul": [2, 2]}, False),
    ({"enemy-dmg": 1.0, "weapon-info": "spell"}, False),
    ({"enemy-dmg": 1.0, "conditionals": []}, False),
    ({"enemy-dmg": 1.0, "unknown": True}, False),
    ({}, False),
    ({"enemy-dmg": 1}, False),
])
def test_raw_modifier_is_strict_and_a_merge_boundary(modifier, neutral):
    raw = HITS.split("void RawEffects(", 1)[1].split("void Projectile(", 1)[0]
    for guard in ('data.GetType() == SValueType::Dictionary', 'keys.length() == 1',
                  'keys[0] == "enemy-dmg"', 'enemyDmg.GetType() == SValueType::Float',
                  'enemyDmg.GetFloat() == 1.0f'):
        assert guard in raw
    assert raw.index("mergeStart = packets.length();") < raw.index("continue;", raw.index("mergeStart = packets.length();"))
    assert "j >= int(mergeStart)" in raw
    assert re.search(r'Omit\("effect modifier changes targeting, intensity or conditions", true\);\s*break;', raw)
    omit = HITS.split("void Omit(", 1)[1].split("int64 Scale(", 1)[0]
    assert "partial = true;" in omit
    assert 'classification = conditional ? "conditional" : "unknown";' in omit
    assert "reason = why;" in omit
    assert (list(modifier) == ["enemy-dmg"] and type(modifier["enemy-dmg"]) is float
            and modifier["enemy-dmg"] == 1.0) is neutral


def test_inspector_has_native_focusable_controls_and_a_plus_tab_entry():
    tree = ET.fromstring((MODULE / "gui/hwp_impact_inspector.gui").read_text())
    buttons = list(tree.iter("scalebutton"))
    assert len(buttons) == 7
    assert len({button.attrib["nav-pos"] for button in buttons}) == 7
    assert {button.attrib["func"] for button in buttons} == {
        "skills", "items", "previous", "next", "page-previous", "page-next", "close",
    }
    assert all('"' + button.attrib["func"] + '"' in INSPECTOR for button in buttons)
    assert 'm_manager.CloseWindow(this)' in INSPECTOR
    assert INSPECTOR.count('m_input.m_interactableIndex =') == 1  # constructor only
    refresh = INSPECTOR.split("void Refresh()", 1)[1].split("void OnFunc", 1)[0]
    assert 'm_input.m_interactableIndex =' not in refresh
    assert 'ClearChildren(' not in INSPECTOR
    assert 'HWP::Options::Register("impacttips.inspect"' in SOURCE
    assert 'gm.m_windowManager.AddWindowObject(HWPImpactInspector(gm.m_guiBuilder))' in SOURCE
    config = json.loads((MODULE / "module.json").read_text())
    assert any(setting.get("option") == "impacttips.inspect" for setting in config["config"]["settings"])


def test_oversized_extensions_fall_back_without_leaking_measured_blocks():
    assert "bool TryAppend(" in LIB
    assert LIB.index("if (!Fits(tip, height, requiredWidth))") < LIB.index("tip.m_blocks.m_blocks.insertLast(block)")
    assert "block.Cleanup();" in LIB
    assert 'TryAppend(tip, g_detailsHint, width)' in LIB
    assert 'float width = comparison.GetSize().x;' in LIB
    assert 'if (comparison.m_tooltipMain !is null) width += 4;' in LIB
    assert 'if (comparison.m_tooltipOff !is null) width += 4;' in LIB
    assert 'HWP::ItemInsights::Fits(m_tip)' in HUD
    assert 'HWP::ImpactTips::Text("details_hint")' in HUD


def test_central_item_and_comparison_routing_defers_until_native_assembly():
    gui = ROOT / "mods/hwplib/scripts/GUI"
    tooltip = (gui / "Tooltip.as").read_text()
    compare = (gui / "CompareItemTooltip.as").read_text()
    original = (gui / "CompareItemTooltip.as.orig").read_bytes()
    assert original == (ROOT / "gamecode/sdk/hoh2/scripts/GUI/CompareItemTooltip.as").read_bytes()
    metadata = json.loads((ROOT / "mods/hwplib/module.json").read_text())
    assert "scripts/GUI/CompareItemTooltip.as" in metadata["overrides"]
    item = tooltip.split("ToolTip@ CreateItemTooltip(", 1)[1].split("ToolTip@ CreateTrinketTooltip(", 1)[0]
    assert item.count("if (decorate) HWP::ItemInsights::Decorate(") == 3
    assert item.index("tt.Initialize(blocks, icons, tooltipWidth);") < item.index("HWP::ItemInsights::Decorate(tt, item)")
    assert compare.count("CreateItemTooltip(") == 3
    assert compare.count(", false);") == 3
    assert compare.index("ctt.Initialize();") < compare.index("HWP::ItemInsights::DecorateComparison(")
    assert "tip.m_insightItem is item" in LIB
    assert LIB.index("@tip.m_insightItem = item;") < LIB.index("g_provider.Describe(item, GetLocalPlayerRecord())")
    for pane, item_name in (("Hover", "hover"), ("Main", "main"), ("Off", "off")):
        assert f"DecoratePane(comparison.m_tooltip{pane}, {item_name}, width, fits);" in LIB
    assert "Fits(comparison, 0, width)" in LIB


def test_inspector_pages_match_body_font_and_keep_full_source_for_resize():
    assert 'Tweak::ParseStringToFont("text")' in INSPECTOR
    assert 'font.BuildText(text, width)' in INSPECTOR
    assert 'measured.GetWidth() <= width && measured.GetHeight() <= height' in INSPECTOR
    assert 'measured.Cleanup();' in INSPECTOR
    assert 'm_sourceText = text;' in INSPECTOR
    assert 'Utf8Boundary(text, start + uint(middle))' in INSPECTOR
    assert 'start += uint(best);' in INSPECTOR
    assert 'm_textHeight = m_height - 78 - textY;' in INSPECTOR
    assert 'm_pages[m_page], max(1, m_width - 16)' in INSPECTOR
    assert 'clip.m_height = max(1, m_textHeight)' in INSPECTOR


def test_unsupported_items_use_one_message_without_a_generic_header():
    assert 'return weapon.isEmpty() ? Text("unsupported_short") : weapon + "\\n" + Text("unsupported_short");' in SOURCE
    weapon = DEFINITION.split("string WeaponDamageText(", 1)[1]
    assert "cast<Equipment::Item>(item)" in weapon
    for slot in ("MainHand", "OffHand", "TwoHanded"):
        assert f"slot != Equipment::Slot::{slot}" in weapon
    assert weapon.index("return \"\";") < weapon.index('".hwp.impacttips.weapon_base"')
    assert 'string result = Text("title")' not in SOURCE
    assert 'attackPower == 0 && spellPower == 0 && attackDamage == 0 && spellDamage == 0 && cooldowns.isEmpty()' in SOURCE


def test_definition_preview_selects_rank_and_restores_fetch_context():
    preview = DEFINITION.split("HitDamagePreview@ DefinitionPreview(", 1)[1].split("string DefinitionDamageText(", 1)[0]
    assert "level < 1 || level > int(definition.m_levelParams.length())" in preview
    assert "definition.m_levelParams[0]" in preview
    assert "if (level > 1) params.insertAt(0, definition.m_levelParams[level - 1]);" in preview
    assert "record.GetSkillLevel(mod)" in preview
    assert "mod.m_levelParams[rank - 1]" in preview
    saved = preview.index("array<SValue@> previous = player.m_currSkillData;")
    cleared = preview.index("player.m_currSkillData.resize(0);")
    restored = preview.index("player.m_currSkillData = previous;")
    assert saved < cleared < preview.index('GetDictionaryEntry("binds")') < restored
    assert "return " not in preview[cleared:restored]
    for operation in ("InstantiateClass(", ".Initialize(", ".Equip(", ".Unequip(",
                      ".DamageActor(", ".DoAction(", ".Apply(", ".Produce(", "Stats::Add("):
        assert operation not in DEFINITION


@pytest.mark.parametrize("viewport,tip,extra,comparison_width,expected", [
    ((640, 360), (140, 150), 100, 140, True),
    ((320, 180), (140, 150), 30, 140, False),
    ((320, 180), (140, 80), 40, 428, False),
    ((200, 180), (140, 80), 40, 140, True),
    ((100, 100), (140, 80), 0, 140, False),
])
def test_fit_geometry_model(viewport, tip, extra, comparison_width, expected):
    # Geometry only. Native font size/scale correctness still requires GameLab.
    fits = max(tip[0], comparison_width) <= viewport[0] - 8 and tip[1] + extra <= viewport[1] - 16
    assert fits is expected
    assert "max(size.x, requiredWidth) <= float(g_gameMode.m_wndWidth) - 8" in LIB
    assert "size.y + extraHeight <= float(g_gameMode.m_wndHeight) - 16" in LIB


@pytest.mark.parametrize("text", ["ascii", "Crème brûlée", "傷害與裝備", "⚔️ shield", "a" * 1000])
def test_utf8_page_boundary_model_never_splits_a_codepoint(text):
    data = text.encode("utf-8")
    assert "(uint(text[end]) & 0xc0) == 0x80" in INSPECTOR
    for end in range(len(data) + 1):
        boundary = end
        while boundary > 0 and boundary < len(data) and data[boundary] & 0xC0 == 0x80:
            boundary -= 1
        assert data[:boundary].decode("utf-8") + data[boundary:].decode("utf-8") == text
