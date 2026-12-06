"""Source contracts for the real Shadow Strike definition acceptance check."""
from pathlib import Path
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[1]
CHECK = (ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactAdditionalChecks.as").read_text()
AUTHORED = (ROOT / "mods/classes/players/hwp/thief/skills/shadow_strike.sval").read_text()
NATIVE_LEAP = (ROOT / "gamecode/sdk/hoh2/scripts/Behaviors/Actors/Skills/PlayerSkillLeap.as").read_text()
NATIVE_DEF = (ROOT / "gamecode/sdk/hoh2/scripts/Behaviors/Actors/Player/PlayerClass.as").read_text()
NATIVE_DAMAGE = (ROOT / "gamecode/sdk/hoh2/scripts/Behaviors/Actors/Player/PlayerBase.as").read_text()


def test_authored_leap_landing_and_rank_values():
    root = ET.fromstring(AUTHORED.split("\n", 1)[1])
    assert root.find("string[@name='type']").text == "spell"
    skill = root.find("dict[@name='skill']")
    assert skill.find("string[@name='class']").text == "Skills::PlayerSkillLeap"
    assert [int(node.text) for node in root.findall(".//int[@name='strike-dmg']")] == [60, 80, 100, 120, 150]
    explosion = skill.find("array[@name='land-effects']/dict")
    assert explosion.find("string[@name='class']").text == "Explode"
    assert explosion.find("array[@name='effects']/dict/string[@name='physical-bind']").text == "strike-dmg"
    assert 'LoadEffects(unit, params, "land-")' in NATIVE_LEAP
    assert "ApplyEffects(m_landEffects, m_owner, UnitPtr(), pos, m_direction, 1.0f" in NATIVE_LEAP


def test_oracle_matches_native_spell_source():
    assert 'm_type = ParsePlayerSkillType(GetParamString(u, skillData, "type", false))' in NATIVE_DEF
    assert "currStats.SpellPower) / Tweak::DamagePowerDivisor" in NATIVE_DAMAGE
    assert "currStats.PhysicalDamageMul" in NATIVE_DAMAGE
    expected = CHECK.split("int64 Expected(", 1)[1].split("bool Has(", 1)[0]
    assert "stats.SpellPower" in expected and "stats.PhysicalDamageMul" in expected
    assert "ImpactTips" not in expected
    assert "player.GetSkill(def.m_idHash)" in CHECK
    assert "player.m_record.GetSkillLevel(def) == rank ? live.m_modDamageMul : 1.0f" in CHECK


def test_real_definition_and_state_are_checked():
    leap = CHECK.split('auto leap = GameLabImpactFamilyChecks::Find("hwp_thief_shadow_strike")', 1)[1].split("auto recoil =", 1)[0]
    for text in ("{60, 80, 100, 120, 150}", "rank <= 5", "Expected(player, bases[rank - 1]", 'Has(preview, expected, "hit_explosion")', "preview.partial", 'preview.classification == "damage"', 'preview.reason.findFirst("leap")', 'preview.reason.findFirst("landing")', "preview.sourceId == leap.m_idHash", "preview.sourceType == leap.m_type", "level == record.GetSkillLevel(leap)", "live is player.GetSkill(leap.m_idHash)", '"damage-dealt-" + leap.m_idHash'):
        assert text in leap
    for text in ("fetch[i] is player.m_currSkillData[i]", "equipment[i] is record.equipped.m_items[i]", "skills[i] is player.m_skills[i]"):
        assert text in CHECK


def test_synthetic_burning_meteor_uses_native_rank_one_bind_and_restores_context():
    sdk = ROOT / "gamecode/sdk/hoh2/players/wizard"
    meteor = (sdk / "skills/wiz_meteor_shower.sval").read_text()
    burning = (sdk / "units/meteor_burning.unit").read_text()
    assert '<int name="meteor-dmg">100</int>' in meteor
    assert '<string name="physical-bind">meteor-dmg</string>' in burning
    assert '<string name="fire-bind">meteor-dmg</string>' in burning
    assert 'players/wizard/units/meteor_burning_area.unit' in burning
    section = CHECK.split('auto meteor = GameLabImpactFamilyChecks::Find("wiz_meteor")', 1)[1].split('auto leap =', 1)[0]
    for text in ('meteor.m_levelParams[0].GetDictionaryEntry("binds")', 'context.insertLast(binds)', 'player.FetchData("meteor-dmg")', 'boundDamage.GetInteger() == 100', '"players/wizard/units/meteor_burning.unit"', 'Expected(player, 100, 100, 0, 1.0f)', 'preview.damage.length() == 1', 'Has(preview, expected, "hit_explosion")', 'preview.partial', 'additional spawned burning area damage excluded', '"players/wizard/units/comet.unit"', '!unknownHandled && unknown.damage.isEmpty()'):
        assert text in section
    assert 'context = { meteor.m_levelParams[0] }' not in section
    assert section.index('player.m_currSkillData = context;') < section.index('player.FetchData("meteor-dmg")') < section.index('ReadKnownSpawn(preview, burning.Build(), 0)') < section.index('player.m_currSkillData = before;') < section.index('bool valid =')
    assert 'm_currSkillData[i].GetDictionaryEntry(name)' in NATIVE_DAMAGE
