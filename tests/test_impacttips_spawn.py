"""Static contracts for the owner-forwarding meteor reader."""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/SpawnDamage.as").read_text()
SDK = ROOT / "gamecode/sdk/hoh2"


def test_exact_meteor_and_pure_reader():
    assert 'path != "players/wizard/units/meteor.unit"' in SOURCE
    assert 'path != "players/wizard/units/meteor_burning.unit"' in SOURCE
    assert 'path != "players/wizard/units/comet.unit"' not in SOURCE
    assert 'additional spawned burning area damage excluded' in SOURCE
    assert SOURCE.index('return false;') < SOURCE.index('Resources::GetUnitProducer(path)')
    assert 'producer.GetBehaviorParams()' in SOURCE
    for forbidden in ('Initialize(', 'InstantiateClass(', 'SpawnUnit(', 'GetScriptBehavior('):
        assert forbidden not in SOURCE


def test_shared_limits_and_per_application_guards():
    for text in ('depth > 4', 'depth + 1 > 4', 'visited >= 128', 'result.visited++',
                 '"units"', '"split-effect-intensity"', '"hit-self"',
                 '"hit-same-team"', '"hit-different-team"', '"team-override"',
                 'result.RawEffectEntries(entries, "hit_explosion", depth + 2)',
                 'delayed meteor explosion'):
        assert text in SOURCE


def test_native_owner_and_intensity_contract():
    bomb = (SDK / 'scripts/Behaviors/BombBehavior.as').read_text()
    spawn = (SDK / 'scripts/SpawnUnitBase.as').read_text()
    action = (SDK / 'scripts/Behaviors/Actions/IAction.as').read_text()
    meteor = (SDK / 'players/wizard/units/meteor.unit').read_text()
    assert 'm_owner.m_unit.FetchData(name)' in bomb
    assert 'plr.PrepareSkillFetchData(weaponInfo)' in bomb
    assert 'DoActions(m_actions, GetOwner(), null' in bomb
    assert 'float intensity = 1.0' in action
    assert 'ownedUnit.Initialize(!owner.IsValid() ? null : cast<Actor>(owner.GetScriptBehavior()), intensity' in spawn
    assert '<behavior class="BombBehavior">' in meteor
    assert '<string name="physical-bind">meteor-dmg</string>' in meteor
    assert '<string name="fire-bind">meteor-dmg</string>' in meteor


def test_burning_variant_native_schema_and_reachable_binding():
    units = SDK / 'players/wizard/units'
    for name in ('meteor.unit', 'meteor_burning.unit'):
        behavior = ET.parse(units / name).getroot().find('behavior')
        assert behavior.attrib['class'] == 'BombBehavior'
        actions = behavior.find("array[@name='actions']")
        explosion = actions.find('dict')
        assert explosion.find("string[@name='class']").text == 'Explode'
        assert float(explosion.find("float[@name='dist-scaling']").text) == 1000
        damage = explosion.find("array[@name='effects']/dict")
        assert damage.find("string[@name='class']").text == 'Damage'
        for channel in ('physical-bind', 'fire-bind'):
            assert damage.find(f"string[@name='{channel}']").text == 'meteor-dmg'
        for guard in ('split-effect-intensity', 'hit-self', 'hit-same-team',
                      'hit-different-team', 'team-override'):
            assert explosion.find(f"*[@name='{guard}']") is None
    burning = ET.parse(units / 'meteor_burning.unit').getroot()
    assert burning.find(".//string[@name='unit']").text == 'players/wizard/units/meteor_burning_area.unit'
    spawner = ET.parse(units / 'meteor_spawner.unit').getroot()
    assert spawner.find(".//string[@name='unit-bind']").text == 'meteor-unit'
    skill = (SDK / 'players/wizard/skills/wiz_meteor_shower.sval').read_text()
    ground = skill.split('<string name="id">wiz_meteor_ground</string>', 1)[1].split('<string name="id">wiz_meteor_comet</string>', 1)[0]
    assert '<string name="meteor-unit">players/wizard/units/meteor_burning.unit</string>' in ground
    assert '<string name="class">Modifiers::ModifySummons</string>' in ground
    assert '<string name="unit">players/wizard/units/meteor_burning.unit</string>' in ground
    for value in ('100', '125', '150', '200', '250'):
        assert f'<int name="meteor-dmg">{value}</int>' in skill


def test_comet_intensity_modifier_is_not_whitelisted():
    comet = ET.parse(SDK / 'players/wizard/units/comet.unit').getroot()
    assert comet.find('behavior').attrib['class'] == 'BombBehavior'
    assert comet.find(".//string[@name='intensity-mul-bind']").text == 'comet-dmg-mul'
    skill = (SDK / 'players/wizard/skills/wiz_meteor_shower.sval').read_text()
    for value in ('1.25', '1.50', '1.75'):
        assert f'<float name="comet-dmg-mul">{value}</float>' in skill
