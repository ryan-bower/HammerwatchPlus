import json
import math
import re
from pathlib import Path
from xml.etree import ElementTree as ET

import pytest


ROOT = Path(__file__).resolve().parents[1]
SDK = ROOT / "gamecode/sdk/hoh2"
SCRIPT = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactSpiritWolvesChecks.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-spirit-wolves.json"


def sdk_file(path):
    file = SDK / path
    if not file.is_file():
        pytest.skip(f"SDK source unavailable at {file}")
    return file.read_text()


def field(parent, name):
    matches = [child for child in parent if child.get("name") == name]
    assert len(matches) == 1
    return matches[0]


def test_rank_binds_and_fan():
    text = sdk_file("players/ranger/skills/beasts_spirit_wolves.sval")
    text = re.sub(r"<!--.*?-->", "", text, flags=re.S)
    text = re.sub(r"(?m)^\s*%include[^\n]*$", "", text)
    root = ET.fromstring(text)
    skill = field(root, "skill")
    assert field(root, "type").text == "spell"
    assert field(skill, "class").text == "Skills::PlayerSkillDirectional"
    layers = [skill, *field(root, "upgrades")]
    base = field(skill, "binds")
    def resolve(layer, name):
        groups = [field(layer, "binds"), base]
        return next(int(node.text) for group in groups for node in group if node.get("name") == name)
    assert [resolve(layer, "spirit-dmg") for layer in layers] == [60, 70, 80, 90, 100]
    assert [resolve(layer, "spirit-num") for layer in layers] == [5, 5, 6, 6, 7]
    action = field(field(skill, "actions"), "cast")[0]
    assert field(action, "class").text == "ShootProjectileFan"
    assert field(action, "projectiles-bind").text == "spirit-num"
    assert field(action, "projectile").text == "players/ranger/projectiles/spectral_wolf.unit"


def test_wolf_explosion_effect():
    text = sdk_file("players/ranger/projectiles/spectral_wolf.unit")
    text = re.sub(r"<!--.*?-->", "", text, flags=re.S)
    assert '<float name="dist-scaling">1000</float>' in text
    assert '<string name="physical-bind">spirit-dmg</string>' in text
    assert '<string name="ice-bind">spirit-dmg</string>' in text
    assert "split" not in text.lower()


def test_native_intensity_and_owner_chain():
    paths = {
        "target": "scripts/Behaviors/Actors/Player/PlayerTargetingHelper.as",
        "directional": "scripts/Behaviors/Actors/Skills/PlayerSkillDirectional.as",
        "timeline": "scripts/Behaviors/Actors/Skills/PlayerSkill.as",
        "fan": "scripts/Behaviors/Actions/ShootProjectileFan.as",
        "shoot": "scripts/Behaviors/Actions/ShootProjectile.as",
        "projectile": "scripts/Behaviors/Projectiles/NewProjectile.as",
        "explode": "scripts/Behaviors/Actions/Explode.as",
        "round": "scripts/Behaviors/Armor.as",
    }
    src = {key: sdk_file(path) for key, path in paths.items()}
    assert "skill.Activate(aimDir, 1.0f)" in src["target"]
    assert "m_timeline.m_intensityTarget = intensity" in src["directional"]
    assert "m_posTarget, m_dirTarget, m_intensityTarget" in src["timeline"]
    assert "class ShootProjectileFan : ShootProjectile" in src["fan"]
    assert "p.Initialize(owner, ProjectileTargetDir(shootDir, target), intensity" in src["shoot"]
    assert "ApplyEffects(m_hitEffects, m_owner, unit, pos, m_dir, m_intensity, m_husk)" in src["projectile"]
    assert "m_distScaling < 500" in src["explode"]
    assert "int(f + 0.5f)" in src["round"]


def test_two_channel_rounding_is_per_hit():
    def damage_round(value):
        return math.floor(value + 0.5) if value > 0 else 0
    base, common, physical, ice = 60, 1.01, 1.0, 1.0
    packet = damage_round(base * common * physical) + damage_round(base * common * ice)
    assert packet == 122
    assert packet != damage_round(base * common * (physical + ice))
    assert packet != 5 * packet


def test_oracle_scope_and_scenario():
    text = SCRIPT.read_text()
    for token in ("DefinitionPreview(def, rank, record)", "rank <= 5", "stats.PhysicalDamageMul", "stats.IceDamageMul", "damage_round(", "level == rank", "modifiersClear", "preview.partial", '"hit_explosion"', "player.m_currSkillData", "record.equipped.m_items", "record.pickedSkills", "record.pickedComboSkills", "record.pickedTempSkills", "record.hp", "record.mana", "p < 8"):
        assert token in text
    for forbidden in (".Initialize(", "SkillUp(", "randf(", "DamageActor(", ".Apply("):
        assert forbidden not in text
    scenario = json.loads(SCENARIO.read_text())
    expanded = json.loads((ROOT / "gamelab/scenarios/impacttips-expanded-family-checks.json").read_text())
    assert scenario["mods"] == expanded["mods"]
    assert scenario["fixture"] == "town-wizard-impacttips"
    assert any(step.get("line") == "hwp impactwolves" for step in scenario["steps"])
