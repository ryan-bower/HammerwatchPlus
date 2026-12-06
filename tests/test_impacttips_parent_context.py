"""Source and host-model contracts; AngelScript is not executed here."""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/DefinitionDamage.as").read_text()
DATA = ROOT / "mods/firearms/players/hwp/firearms/skills/sniper_snipe.sval"


def test_recoil_data_is_a_class_override_on_snipe():
    xml = DATA.read_text().replace('%include "players/skills_cost.inc"', '')
    root = ET.fromstring(xml)
    assert root.find("./string[@name='id']").text == "hwp_fs_snipe"
    recoil = next(d for d in root.iter('dict') if d.find("./string[@name='id']") is not None
                  and d.find("./string[@name='id']").text == 'hwp_fs_snipe_recoil')
    skill = recoil.find("./dict[@name='skill']")
    assert skill.find("./string[@name='class']").text == 'HWPFirearmsSnipeRecoil'
    assert skill.find("./array[@name='timeline']") is None
    assert root.find("./dict[@name='skill']/array[@name='timeline']") is not None


def test_projection_contract_is_narrow_bounded_and_restores_context():
    assert 'HashString("hwp_fs_snipe_recoil")' in SOURCE
    assert 'GetParamString(player.m_unit, ownParams, "class", false) == "HWPFirearmsSnipeRecoil"' in SOURCE
    assert 'parent !is definition' in SOURCE and 'parent.m_modSkills[i] is definition' in SOURCE
    assert 'parentRank > 0 && parentRank <= int(parent.m_levelParams.length())' in SOURCE
    assert 'overrideDef is null && record.GetSkillLevel(definition) == level && live !is null' in SOURCE
    assert 'HitDamagePreview result(player, definition is null ? PlayerSkillType::None : definition.m_type' in SOURCE
    assert 'Parent skill projection for modifier rank; no standalone cast; current stats; equipment/stat changes excluded' in SOURCE
    assert 'player.m_currSkillData = previous;' in SOURCE
    assert 'ReadCustomAction(result, data, type, depth)' in SOURCE


def test_host_model_layer_order_and_context_restoration():
    parent = [{'damage': 3, 'class': 'snipe'}, {'damage': 5}]
    mods = [([{'class': 'recoil', 'value': 1}, {'value': 2}], 1),
            ([{'pierce': 2}, {'pierce': 4}], 2)]
    params = [parent[1], parent[0]]
    for index, (levels, owned) in enumerate(mods):
        rank = 2 if index == 0 else owned
        params.insert(0, levels[0])
        if rank > 1:
            params.insert(0, levels[rank - 1])
    def fetch(key):
        return next(p[key] for p in params if key in p)
    context = ['original']
    previous = context[:]
    context[:] = [p.get('binds') for p in params if 'binds' in p]
    assert (fetch('value'), fetch('pierce'), fetch('damage'), fetch('class')) == (2, 4, 5, 'recoil')
    context[:] = previous
    assert context == ['original']
    assert 'int rank = mod is overrideDef ? overrideRank : record.GetSkillLevel(mod);' in SOURCE
    assert 'params.insertAt(0, mod.m_levelParams[rank - 1]);' in SOURCE
