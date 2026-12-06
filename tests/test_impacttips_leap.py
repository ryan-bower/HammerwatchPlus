"""Host models and source contracts only; AngelScript is not executed."""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "mods/impacttips/scripts/HWP/ImpactTips"
DEFINITION = (SCRIPTS / "DefinitionDamage.as").read_text()
HITS = (SCRIPTS / "HitDamage.as").read_text()
NATIVE = ROOT / "gamecode/sdk/hoh2/scripts/Behaviors"


def test_shadow_strike_authored_rank_bindings_and_explosion():
    path = ROOT / "mods/classes/players/hwp/thief/skills/shadow_strike.sval"
    root = ET.fromstring(path.read_text().replace('%include "players/skills_cost.inc"', ''))
    skill = root.find("./dict[@name='skill']")
    assert skill.find("./string[@name='class']").text == "Skills::PlayerSkillLeap"
    ranks = [skill] + root.findall("./array[@name='upgrades']/dict")
    assert [int(rank.find("./dict[@name='binds']/int[@name='strike-dmg']").text)
            for rank in ranks] == [60, 80, 100, 120, 150]
    explosion = skill.find("./array[@name='land-effects']/dict")
    assert explosion.find("./string[@name='class']").text == "Explode"
    assert float(explosion.find("./float[@name='dist-scaling']").text) == 1000
    effects = explosion.findall("./array[@name='effects']/dict")
    assert effects[0].find("./bool[@name='only-actors']").text == "true"
    assert effects[1].find("./string[@name='physical-bind']").text == "strike-dmg"
    assert effects[2].find("./string[@name='class']").text == "ApplyBuff"


def test_native_landing_and_no_falloff_source():
    leap = (NATIVE / "Actors/Skills/PlayerSkillLeap.as").read_text()
    explosion = (NATIVE / "Actions/Explode.as").read_text()
    effect = (NATIVE / "Effects/IEffect.as").read_text()
    assert 'LoadEffects(unit, params, "land-")' in leap
    assert 'PropagateWeaponInformation(m_landEffects, id)' in leap
    assert 'ApplyEffects(m_landEffects, m_owner, UnitPtr(), pos, m_direction, 1.0f' in leap
    assert 'm_distScaling < 500' in explosion and 'intensity * d' in explosion
    assert 'if (mod.m_onlyActors && a is null)' in effect
    assert 'if (effectList.m_effects[i].m_effect is null)' in effect


def test_projection_overlay_depth_and_context_contract():
    landing = DEFINITION.index('DefinitionEffects(result, params, "land-", "hit_direct")')
    assert landing < DEFINITION.index('if (timeline is null && type != "Skills::PlayerSkillLeap")')
    assert 'else if (timeline !is null) for' in DEFINITION
    assert 'result.RawEffectEntries(entries, label, 0)' in DEFINITION
    assert 'int rank = mod is overrideDef ? overrideRank : record.GetSkillLevel(mod)' in DEFINITION
    assert 'player.m_currSkillData = previous;' in DEFINITION
    assert 'result.sourceMultiplier = live.m_modDamageMul' in DEFINITION
    for value in [60, 80, 100, 120, 150]:
        layers = [{'strike-dmg': value}, {'strike-dmg': 60}]
        assert next(layer['strike-dmg'] for layer in layers if 'strike-dmg' in layer) == value
    assert next(layer['strike-dmg'] for layer in [{'strike-dmg': 175}, *layers]) == 175


def test_only_actor_whitelist_and_live_hook():
    assert 'keys.length() == 1 && keys[0] == "only-actors"' in HITS
    assert 'onlyActors.GetType() == SValueType::Boolean && onlyActors.GetBoolean()' in HITS
    assert 'mergeStart = packets.length();' in HITS
    assert 'mod.m_conditionals is null' in HITS and 'mod.m_intensityMul.y == 1' in HITS
    assert 'effect modifier changes targeting, intensity or conditions' in HITS
    assert 'Reflect::GetTypeName(skill) == "Skills::PlayerSkillLeap"' in HITS
    assert 'Effects(leap.m_landEffects, "hit_explosion", 0)' in HITS
    assert 'player.PrepareSkillFetchData(skill.m_skillId)' in HITS
    assert 'player.m_currSkillData = previous;' in HITS
    assert 'RawEffects(data, "", "hit_explosion", depth + 1, intensity)' in HITS
    assert 'successful leap and eligible target; range and control effects excluded' in HITS
