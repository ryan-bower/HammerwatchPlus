"""Static contracts for the bounded raw trap reader."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/HitDamage.as").read_text()
TRAP = SOURCE.split("void KnownTrap(", 1)[1].split("void Projectile(", 1)[0]


def test_only_known_traps_are_read_without_instantiation():
    assert 'KnownTrap(data, depth + 1)' in SOURCE
    for path in ('bear_trap.unit', 'bear_trap_ice.unit'):
        assert f'players/ranger/units/{path}' in TRAP
    assert TRAP.index('unsupported spawned unit') < TRAP.index('Resources::GetUnitProducer(path)')
    for forbidden in ('Initialize(', 'InstantiateClass(', 'SpawnUnit(', 'GetScriptBehavior('):
        assert forbidden not in TRAP


def test_trap_shares_budget_and_accounts_for_nesting():
    for text in ('visited >= 128', 'depth + 1 > 4', 'depth + 2 > 4',
                 'RawEffects(action, "", "hit_explosion", depth + 3)',
                 '"CompositeActorTriggeredSkill"', '"OnDeath"',
                 'split-effect-intensity', 'trap action modifier excluded',
                 'trap trigger and explosion intensity depend on targets and distance'):
        assert text in TRAP
