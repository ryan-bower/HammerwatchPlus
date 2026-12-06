from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CUSTOM = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/CustomDamage.as").read_text()
BLINK = (ROOT / "mods/specs/players/hwp/specs/arcane/blink.sval").read_text()
ARCANE = (ROOT / "mods/specs/scripts/HWP/Specs/Arcane.as").read_text()


def test_blink_definition_uses_context_and_fractional_raw_reader():
    assert 'result.sourceId != HashString("hwp_sor_blink")' in CUSTOM
    assert 'result.player.FetchData("bl-dmg")' in CUSTOM
    assert 'result.RawEffectEntries(entries, "hit_direct", depth, intensity)' in CUSTOM
    assert 'GetParamArray(result.player.m_unit, params, "hit-effects", false)' in CUSTOM
    assert 'GetParamDictionary(result.player.m_unit, params, "hit-effect", false)' in CUSTOM
    assert 'result.sourceType != PlayerSkillType::Spell' in CUSTOM
    assert 'requested-rank projection, local owner only' in CUSTOM
    assert 'invalid Blink damage bind' in CUSTOM
    assert 'float intensity = damage / 100.0f' in CUSTOM
    assert 'dmg / 100.0f, false' in ARCANE
    for rank in (25, 30, 35, 40, 50):
        assert f'<int name="bl-dmg">{rank}</int>' in BLINK


def test_blink_refuses_unsupported_live_effect_and_qualifies_recast():
    assert 'Reflect::GetTypeName(wrapper.m_effect) != "HWPSpecsBlink"' in CUSTOM
    assert 'Blink live child effects unavailable' in CUSTOM
    assert 'previous-spell recast' in CUSTOM
    assert 'intensity >= 0.0f && intensity <= 1.0f' in CUSTOM
    for forbidden in ('InstantiateClass', '.Apply(', '.Initialize(', '.Cast('):
        assert forbidden not in CUSTOM
