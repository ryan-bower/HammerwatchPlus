"""Static contracts for the native family-check registry traversal."""
from pathlib import Path
import re


SOURCE = (Path(__file__).resolve().parents[1] / "mods/gamelab-impacttips/scripts/GameLab/ImpactFamilyChecks.as").read_text()


def test_registry_search_shares_bounded_visit_holder():
    assert "class RegistrySearch" in SOURCE
    assert "uint visits = 0;" in SOURCE
    assert "depth > 8 || visits >= 4096" in SOURCE
    assert "visits++;" in SOURCE
    assert "FindIn(def.m_modSkills[i], id, depth + 1)" in SOURCE
    assert "RegistrySearch search;" in SOURCE
    assert SOURCE.count("search.visits < 4096") == 3
    assert "search.FindIn(cls.m_skillDefs[j], id, 0)" in SOURCE
    assert "search.FindIn(item.m_plrSkill, id, 0)" in SOURCE


def test_no_primitive_inout_parameters():
    assert not re.search(r"\b(?:u?int(?:8|16|32|64)?|float|double|bool)\s*&\s*inout\b", SOURCE)


def test_uninstantiated_unpicked_definitions_allow_starting_rank():
    assert "record.GetSkillLevel(def) != 0" not in SOURCE
    assert "player.GetSkill(def.m_idHash) !is null" in SOURCE
    for field, variable in (("pickedSkills", "picked"), ("pickedComboSkills", "combo"), ("pickedTempSkills", "temporary")):
        assert f"if (!record.{field}.get(ids[i], {variable})) {variable} = 0;" in SOURCE
        assert f"{variable} > 0" in SOURCE
    assert "def is null || ranks < 2 || live" in SOURCE
    assert '" missing=" + (def is null) + " ranks=" + ranks' in SOURCE


def test_orb_expectation_includes_native_default_spell_scaling():
    expected = SOURCE.split("int64 Expected(", 1)[1].split("void Check(", 1)[0]
    assert 'if (id != "celestial_orbs")' not in expected
    assert "stats.SpellPower" in expected
