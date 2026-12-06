"""Source contracts only; these do not execute AngelScript."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "mods/impacttips/scripts/HWP/ImpactTips"
HITS = (SCRIPTS / "HitDamage.as").read_text()
DEFINITION = (SCRIPTS / "DefinitionDamage.as").read_text()


def test_orb_application_is_qualified_in_both_readers():
    assert 'DefinitionEffects(result, params, "", "hit_direct")' in DEFINITION
    assert 'Effects(orbs.m_effectList, "hit_direct")' in HITS
    for source in (HITS, DEFINITION):
        assert 'full-intensity orb application; targets and timing vary' in source
        assert 'passive modifiers may trigger effects' in source


def test_unknown_and_mana_shield_are_not_zero_damage_claims():
    assert 'mana shield reduces incoming damage; modifiers may trigger effects' in DEFINITION
    assert '"unrecognized skill class: " + type' in DEFINITION
