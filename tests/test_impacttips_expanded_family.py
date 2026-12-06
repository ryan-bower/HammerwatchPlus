import json
import re
from pathlib import Path
from xml.etree import ElementTree as ET

import pytest


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactExpandedFamilyChecks.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-expanded-family-checks.json"
SDK = ROOT / "gamecode/sdk/hoh2"
HWP = ROOT / "mods/classes"


def resource(path):
    text = re.sub(r"<!--.*?-->", "", path.read_text(), flags=re.S)
    blocks = {}

    def capture(match):
        name, body = match.groups()
        assert name not in blocks
        blocks[name] = body
        return ""

    text = re.sub(r"(?ms)^\s*%defblock\s+(\w+)\s*\n(.*?)^\s*%endblock\s*$", capture, text)
    text = re.sub(r"(?m)^\s*%include\s+[^\n]+$", "", text)
    text = re.sub(r"(?m)^\s*%block\s+(\w+)\s*$", lambda m: blocks[m.group(1)], text)
    text = re.sub(r"(?m)^\s*<loader\b[^>]*>[^<]*</loader>\s*$", "", text)
    assert not re.search(r"(?m)^\s*%", text)
    return ET.fromstring(text)


def field(parent, name):
    matches = [child for child in parent if child.get("name") == name]
    assert len(matches) == 1, (name, len(matches))
    return matches[0]


def value(parent, name):
    return field(parent, name).text.strip()


CASES = [
    (SDK / "players/warrior/skills/berserker_leap.sval", "berserker_leap", "leap-dmg", [120, 140, 170, 200, 240], "Damage", "physical"),
    (SDK / "players/rogue/skills/blades_mortal_strike.sval", "blades_mortal_strike", "mainhand-dmg-mul", [2, 2.5, 3.5, 4.5, 6], "PlayerDamage", "mul"),
    (HWP / "players/hwp/gladiator/skills/barbed_net.sval", "hwp_gladiator_barbed_net", "net-dmg", [30, 45, 60, 75, 90], "Damage", "physical"),
    (HWP / "players/hwp/gladiator/skills/whirl.sval", "hwp_gladiator_whirl", "whirl-mul", [1.5, 1.75, 2, 2.25, 2.5], "PlayerDamage", "mul"),
    (HWP / "players/hwp/thief/skills/caltrops.sval", "hwp_thief_caltrops", "trap-dmg", [20, 30, 40, 50, 60], "Damage", "physical"),
    (HWP / "players/hwp/witchhunter/skills/crows.sval", "hwp_witch_hunter_crows", "crow-dmg", [40, 60, 80, 100, 120], "Damage", "physical"),
    (HWP / "players/hwp/witchhunter/skills/ward.sval", "hwp_witch_hunter_ward", "ward-dmg", [20, 30, 40, 50, 60], "Damage", "fire"),
]


@pytest.mark.parametrize("path,skill_id,bind,expected,effect_type,channel", CASES, ids=[c[1] for c in CASES])
def test_authored_rank_tables_and_effects(path, skill_id, bind, expected, effect_type, channel):
    root = resource(path)
    assert value(root, "id") == skill_id
    assert value(root, "type") == "spell"
    skill = field(root, "skill")
    upgrades = list(field(root, "upgrades"))
    assert len(upgrades) == 4
    layers = [skill, *upgrades]
    base_binds = field(skill, "binds")
    # Native inserts the requested upgrade at index zero, then falls back to base.
    resolved = []
    for rank, layer in enumerate(layers):
        bindings = [field(layer, "binds"), base_binds] if rank else [base_binds]
        candidates = [node for group in bindings for node in group if node.get("name") == bind]
        assert candidates and candidates[0] in list(bindings[0])
        resolved.append(float(candidates[0].text))
    assert resolved == expected

    effects = []
    for node in skill.iter("dict"):
        classes = [child.text for child in node if child.get("name") == "class"]
        if classes and classes[0] in ("Damage", "PlayerDamage"):
            effects.append(node)
    assert len(effects) == 1
    effect = effects[0]
    assert value(effect, "class") == effect_type
    assert value(effect, channel + "-bind") == bind
    assert not any(child.get("name") in {"physical-bind", "fire-bind", "ice-bind", "lightning-bind", "poison-bind", "pure-bind", "mul-bind"} - {channel + "-bind"} for child in effect)
    if effect_type == "PlayerDamage":
        assert value(effect, "off-hand") == "false"


def test_native_bind_precedence_and_spell_scaling_contract():
    player = (SDK / "scripts/Behaviors/Actors/Player/PlayerBase.as").read_text()
    skill_class = (SDK / "scripts/Behaviors/Actors/Player/PlayerClass.as").read_text()
    damage = (SDK / "scripts/Behaviors/Effects/Damage.as").read_text()
    assert "p.insertAt(0, def.m_levelParams[lvl -1])" in player
    assert "auto bind = p[j].GetDictionaryEntry(\"binds\")" in player
    fetch = player.split("SValue@ FetchData(const string &in name)", 1)[1].split("void LoadSkills", 1)[0]
    assert fetch.index("i = 0") < fetch.index("m_currSkillData[i].GetDictionaryEntry(name)") < fetch.index("return data;")
    assert "if (m_type == PlayerSkillType::None)\n\t\t\tm_type = PlayerSkillType::Spell;" in skill_class
    assert "isSpell = weapon.m_type == PlayerSkillType::Spell" in player
    assert "else if (isSpell || isCombo)" in player and "currStats.SpellPower" in player
    assert "m_primary = !GetParamBool(unit, params, \"off-hand\", false, false)" in damage
    assert "m_primary ? stats.MainHand : stats.OffHand" in damage
    for channel in ("Physical", "Fire", "Ice", "Lightning", "Poison", "Pure"):
        assert f"uint32(dmgMul * hand.Damage{channel})" in damage


def test_berserker_landing_and_bounded_diagnostics():
    skill = field(resource(SDK / "players/warrior/skills/berserker_leap.sval"), "skill")
    assert value(skill, "class") == "Skills::PlayerSkillLeap"
    land = field(skill, "land-effects")
    explosions = [node for node in land if any(child.get("name") == "class" and child.text == "Explode" for child in node)]
    assert len(explosions) == 1
    assert float(value(explosions[0], "dist-scaling")) == 1000
    assert len([node for node in land if any(child.get("name") == "class" and child.text == "SpawnUnit" for child in node)]) == 6
    script = SCRIPT.read_text()
    assert 'i == 0 ? "explosion intensity depends on position or targets"' in script
    for diagnostic in ("modifiersClear=", "found=", "expectedSource=", "classification=", "source=", "multiplier=", "labelCount=", "reason=", "p < 12", "damage=", "label="):
        assert diagnostic in script


def test_ward_is_one_skill_in_four_class_contexts():
    classes = resource(HWP / "players/hwp/witchhunter/class_witchhunter.sval")
    ward = "players/hwp/witchhunter/skills/ward.sval"
    found = []
    for cls in classes:
        skills = field(cls, "skills")
        if any(item.text == ward for item in skills):
            found.append(value(cls, "id"))
    assert found == ["hwp_witch_hunter", "hwp_witch_hunter_inquisitor", "hwp_witch_hunter_pyromancer", "hwp_witch_hunter_hunter"]
    assert value(resource(HWP / ward), "id") == "hwp_witch_hunter_ward"


def test_expanded_oracle_scope_and_guards():
    text = SCRIPT.read_text()
    for skill in ("berserker_leap", "blades_mortal_strike", "hwp_gladiator_barbed_net",
                  "hwp_gladiator_whirl", "hwp_thief_caltrops", "hwp_witch_hunter_crows",
                  "hwp_witch_hunter_ward", "beasts_spirit_wolves"):
        assert skill in text
    for contract in ("GameLabImpactFamilyChecks::Find", "DefinitionPreview(def, rank, record)",
                     "rank <= 5", "stats.SpellPower", "uint32(factor * hand.DamagePhysical)",
                     "record.GetSkillLevel(def) == rank", "player.m_currSkillData", "record.equipped.m_items",
                     "player.m_skills", "damage-dealt-", "deferred"):
        assert contract in text
    for forbidden in ("DamageActor(", ".Apply(", "randf(", "SkillUp("):
        assert forbidden not in text


def test_expanded_scenario_is_bounded_full_stack():
    scenario = json.loads(SCENARIO.read_text())
    assert scenario["fixture"] == "town-wizard-impacttips"
    assert {"classes", "impacttips", "gamelab-impacttips"} <= set(scenario["mods"])
    assert any(step.get("line") == "hwp impactexpanded" for step in scenario["steps"])
    assert any("beasts_spirit_wolves" in step.get("pattern", "") for step in scenario["steps"])
