"""Static source contracts, not AngelScript execution."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/DefinitionDamage.as").read_text()


def test_exact_snipe_types_use_bounded_timeline_reader():
    branch = SOURCE.split('else if (type == "Skills::PlayerSkillDirectional"', 1)[1].split('\n\t\t\telse result.Omit(', 1)[0]
    assert 'type == "HWPFirearmsSnipe"' in branch
    assert 'type == "HWPFirearmsSnipeRecoil"' in branch
    assert 'full-intensity projectile application; later hits and critical effects depend on state' in branch
    assert 'DefinitionAction(result, data, 0)' in branch
    assert 'player.m_currSkillData = previous;' in SOURCE
    assert 'StartsWith(' not in branch
