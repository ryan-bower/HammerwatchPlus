"""Host arithmetic models and source contracts, not AngelScript runtime proof."""

import math
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
HITS = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/HitDamage.as").read_text()
SDK = ROOT / "gamecode/sdk/hoh2/scripts/Behaviors"
NATIVE = (SDK / "Effects/Damage.as").read_text()
ROUND = (SDK / "Armor.as").read_text()


def damage_round(value):
    assert value >= 0
    return 1 if 0 < value < 1 else int(value + 0.5)


def packet(channels, stat, intensity=1.0, player=False):
    if not 0 <= intensity <= 1:
        raise ValueError("unsupported intensity")
    fill = int if player else damage_round
    return sum(damage_round(fill(value * intensity) * stat) for value in channels)


def test_sdk_rounding_and_fill_contracts():
    assert "if (f > 0 && f < 1)" in ROUND
    assert "i = int(f + 0.5f);" in ROUND
    assert "di.PhysicalDamage += damage_round(m_PhysicalDamage * intensity);" in NATIVE
    assert "di.FireDamage += damage_round(m_FireDamage * intensity);" in NATIVE
    assert "float dmgMul = intensity * m_mul;" in NATIVE
    assert "di.PhysicalDamage += uint32(dmgMul * hand.DamagePhysical);" in NATIVE


def test_damage_rounds_each_channel_before_stats_not_after_total():
    assert packet([1], 1.6, 0.5) == 2
    assert damage_round(packet([1], 1.6) * 0.5) == 1
    assert packet([1, 1], 1.6, 0.5) == 4
    assert damage_round(packet([1, 1], 1.6) * 0.5) == 2


def test_player_damage_truncates_before_stats():
    assert packet([3], 1.6, 0.5, player=True) == 2
    assert damage_round(packet([3], 1.6, player=True) * 0.5) == 3


@pytest.mark.parametrize("player", [False, True])
@pytest.mark.parametrize("channels", [[0], [1], [1, 3, 7]])
def test_default_intensity_matches_explicit_full(player, channels):
    assert packet(channels, 1.6, player=player) == packet(channels, 1.6, 1.0, player)


@pytest.mark.parametrize("intensity", [-0.1, math.nan, 1.01, math.inf, -math.inf])
def test_invalid_intensity_refused(intensity):
    with pytest.raises(ValueError):
        packet([1], 1.6, intensity)
    assert "if (!(intensity >= 0 && intensity <= 1))" in HITS


def test_source_passes_intensity_to_native_fill_and_merged_children():
    for signature in ("void RawEffects(", "void RawEffectEntries(", "void Packet(", "bool Fill("):
        assert "float intensity = 1.0f" in HITS.split(signature, 1)[1].split("\n", 1)[0]
    assert "RawEffectEntries(entries, label, depth, intensity);" in HITS
    assert 'RawEffects(data, "", "hit_explosion", depth + 1, intensity);' in HITS
    assert "Packet(packets[i], label, intensity);" in HITS
    assert "Fill(effect, info, 0, intensity)" in HITS
    assert "effect.FillDamage(player, null, info, intensity);" in HITS
    assert "Fill(effect.m_merged[i], info, depth + 1, intensity)" in HITS
    assert HITS.index("Fill(effect, info, 0, intensity)") < HITS.index("int64 value = Scale(info);")


def test_fractional_spawn_and_buff_are_excluded():
    for kind, reason in (("SpawnUnit", "spawned application intensity excluded"),
                         ("ApplyBuff", "non-full-intensity buff application excluded")):
        branch = HITS.split(f'else if (type == "{kind}")', 1)[1].split("\n\t\t\t\t\telse if", 1)[0]
        assert "if (intensity != 1.0f)" in branch
        assert f'Omit("{reason}", true);' in branch
