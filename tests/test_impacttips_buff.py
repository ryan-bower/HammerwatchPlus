"""Source contracts for the deliberately narrow fresh-buff tick reader."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/BuffDamage.as").read_text()
SDK = ROOT / "gamecode/sdk/hoh2"


def test_raw_read_is_bounded_and_does_not_construct_or_apply_buffs():
    for fragment in ('depth > 4', 'result.visited >= 128', 'result.visited++',
                     'Resources::GetSValue(path)', 'RawEffectEntries(entries, "hit_tick", depth + 1)'):
        assert fragment in SOURCE
    for forbidden in ('LoadActorBuff(', 'InstantiateClass(', 'ActorBuff(', '.Apply(',
                      '.Initialize(', 'randf(', 'GetScriptBehavior('):
        assert forbidden not in SOURCE


def test_refuses_ambiguous_damage_and_self_targets():
    for fragment in ('type != "ApplyBuff"', '"target-self"', '"chance"',
                     'duration <= 0', '"freq", false, 0) <= 0',
                     'cls.GetString() != "Damage"', 'SValueType::Integer',
                     'unsupported or bound parameter', 'keys.length() == 1',
                     'fresh buff full-intensity single tick', 'refresh, stacks and procs excluded'):
        assert fragment in SOURCE
    assert SOURCE.index('if (!foundDamage)') < SOURCE.index('result.RawEffectEntries(')


def test_source_anchors_and_representative_fixed_buff():
    apply = (SDK / 'scripts/Behaviors/Effects/ApplyBuff.as').read_text()
    buff = (SDK / 'scripts/Behaviors/Actors/ActorBuff.as').read_text()
    defs = (SDK / 'players/sorcerer/buffs_sorcerer.sval').read_text()
    assert 'm_ignoreIntensity ? 1.0f : intensity' in apply
    assert 'ApplyEffects(m_def.m_tickEffects, m_owner, actor.m_unit' in buff
    assert 'm_intensity = (m_intensity + other.m_intensity) / 2' in buff
    assert '%block FlamewalkerDamage 1 15' in defs
    assert '%block FlamewalkerDamage 2 30' in defs
    assert '%block FlamewalkerDamage 3 45' in defs


def test_live_buff_uses_native_fields_and_shares_traversal():
    live = SOURCE.split('bool ReadLiveBuffDamage(', 1)[1]
    for fragment in ('IEffect@ effect, int depth = 0', 'Reflect::GetTypeName(effect) != "ApplyBuff"',
                     'cast<ApplyBuff>(effect)', 'depth > 8', 'result.visited >= 128',
                     'result.visited++', 'applied.m_targetSelf', 'applied.m_chance <= 0.0f',
                     'applied.m_weaponInfo != result.sourceId', 'applied.m_buff',
                     'applied.m_duration >= 0 ? applied.m_duration : buff.m_duration',
                     'duration <= 0', 'buff.m_tickFreq <= 0', 'buff.m_tickEffects is null',
                     'single tick if it occurs', 'result.Effects(buff.m_tickEffects, "hit_tick", depth + 1)'):
        assert fragment in live
    for forbidden in ('LoadActorBuff(', 'ActorBuff(', 'SetWeaponInformation(',
                      'PropagateWeaponInformation(', '.Apply(', '.Initialize(', 'randf('):
        assert forbidden not in live
