"""Host-side source contracts and models, not AngelScript execution."""

import re
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "mods/impacttips/scripts/HWP/ImpactTips"
HITS = (SCRIPTS / "HitDamage.as").read_text()
DEFINITION = (SCRIPTS / "DefinitionDamage.as").read_text()
RAW = HITS.split("void RawEffectEntries(", 1)[1].split("void Projectile(", 1)[0]


def merge_model(entries):
    """Model compatible damage and conservative unknown-effect invalidation."""
    packets = []
    merge_start = 0
    unknown_merge = False
    for kind, value in entries:
        if kind == "boundary":
            merge_start = len(packets)
            unknown_merge = False
        elif kind == "unsupported":
            unknown_merge = True
            for packet in packets[merge_start:]:
                packet[1] = True
        elif kind == "non_damage":
            continue
        else:
            if len(packets) > merge_start:
                packets[-1][0] += value
            else:
                packets.append([value, unknown_merge])
    return [value for value, invalid in packets if not invalid]


@pytest.mark.parametrize("entries", [
    [("damage", 10), ("unsupported", 0)],
    [("unsupported", 0), ("damage", 10)],
    [("damage", 10), ("unsupported", 0), ("damage", 20)],
])
def test_unsupported_damage_invalidates_merge_fragment(entries):
    assert merge_model(entries) == []
    assert re.search(r'unknownMerge = true;\s*for \(uint j = mergeStart; j < invalid.length\(\); j\+\+\)\s*invalid\[j\] = true;', RAW)
    assert "invalid.insertLast(unknownMerge);" in RAW
    assert re.search(r'if \(!invalid\[i\]\)\s*Packet\(packets\[i\], label, intensity\);', RAW)


def test_supported_merge_survives_native_modifier_boundary():
    entries = [("damage", 10), ("damage", 20), ("boundary", 0),
               ("damage", 40), ("damage", 5)]
    assert merge_model(entries) == [30, 45]
    assert merge_model(entries + [("unsupported", 0)]) == [30]
    assert re.search(r'mergeStart = packets.length\(\);\s*unknownMerge = false;', RAW)
    assert "j >= int(mergeStart)" in RAW
    assert "merged = packets[j].TryMerge(effect);" in RAW
    assert '@effect = DamagePenetration(unit, data);' in RAW


@pytest.mark.parametrize("amount", [80, 90])
def test_fireball_visual_and_buff_do_not_invalidate_direct_packet(amount):
    assert merge_model([("non_damage", 0), ("damage", amount), ("non_damage", 0)]) == [amount]
    branch = RAW.split('else if (type == "SpawnEffect"', 1)[1].split("\n\t\t\t\t\telse\n", 1)[0]
    for kind in ("ApplyBuffList", "AddStacks", "PlayParticleEffect", "SpawnSelfEffect"):
        assert f'type == "{kind}"' in branch
    assert 'Omit("indirect or conditional effect excluded: " + type, true);' in branch
    assert "unknownMerge" not in branch
    buff = RAW.split('else if (type == "ApplyBuff")', 1)[1].split('else if (type == "SpawnEffect"', 1)[0]
    assert 'ReadBuffDamage(this, data, label, depth + 1)' in buff
    assert "unknownMerge" not in buff
    assert "InstantiateClass(" not in RAW


def test_disabled_beam_periodic_effects_are_not_read():
    for name in ("beam", "chargedBeam"):
        assert re.search(rf'if \({name}\.m_effectPeriod > 0\)\s*'
                         rf'Effects\({name}\.m_effectListPeriodic, "hit_direct"\);', HITS)
    assert re.search(r'if \(GetParamInt\(player\.m_unit, params, "periodic-effects-period", false, 0\) > 0\)\s*'
                     r'DefinitionEffects\(result, params, "periodic-", "hit_direct"\);', DEFINITION)
    assert not (0 > 0)


def test_classless_parent_modifiers_are_conditional():
    preview = DEFINITION.split("HitDamagePreview@ DefinitionPreview(", 1)[1].split("string DefinitionDamageText(", 1)[0]
    assert 'definition.m_type == PlayerSkillType::Mod && definition.m_parentSkill !is null && type.isEmpty()' in preview
    assert 'params[i].GetType() != SValueType::Dictionary' in preview
    assert 'binds.GetType() != SValueType::Dictionary' in preview
    branch = preview.split('if (parentModifier &&', 1)[1].split('else if (type.isEmpty())', 1)[0]
    assert 'result.classification = "conditional";' in branch
    assert 'no standalone cast. Can change parent/triggered damage.' in branch
    assert 'no_direct_damage' not in branch
    assert 'missing skill class; standalone behavior cannot be determined' in preview
    assert 'result.classification = "unknown";' in preview
    assert 'result.Omit("passive modifiers may trigger effects", true);' in preview
