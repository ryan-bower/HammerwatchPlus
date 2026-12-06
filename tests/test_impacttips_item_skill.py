"""Source contracts for the optional item-skill tooltip seam, not game execution."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CORE = (ROOT / "mods/hwplib/scripts/HWP/Core/SkillInsights.as").read_text()
TOOLTIP = (ROOT / "mods/hwplib/scripts/GUI/Tooltip.as").read_text()
IMPACT = (ROOT / "mods/impacttips/scripts/HWP/ImpactTips/ImpactTips.as").read_text()


def test_optional_provider_and_local_owner_guards():
    assert "interface Provider\n" in CORE
    assert "interface ItemSkillProvider\n" in CORE
    seam = CORE.split("void DecorateItemSkill(", 1)[1].split("void Decorate(", 1)[0]
    for guard in ("tip is null", "skill is null", "record is null", "record.actor is null",
                  "record !is GetLocalPlayerRecord()", "skill.m_owner !is record.actor",
                  "g_itemSkillProvider is null", "!g_itemSkillProvider.Enabled()"):
        assert guard in seam
    assert seam.index("return;") < seam.index("g_itemSkillProvider.Describe(skill, record)")
    assert "!ItemInsights::TryAppend(tip, text)" in seam
    assert "ItemInsights::TryAppend(tip, ItemInsights::g_detailsHint)" in seam


def test_live_item_skill_uses_only_owned_hit_calculation():
    provider = IMPACT.split("class ItemSkillProvider :", 1)[1].split("class SkillProvider :", 1)[0]
    assert "record.actor is null" in provider
    assert "skill.m_owner !is record.actor" in provider
    assert "return HitDamageText(skill, record);" in provider
    for forbidden in ("Initialize(", "InstantiateClass(", "equip("):
        assert forbidden not in provider
    assert "SetItemSkillProvider(HWP::ImpactTips::ItemSkillProvider())" in IMPACT
    live = TOOLTIP.split("ToolTip@ CreateSkillTooltip(SValue@ params, Skills::Skill@ skill)", 1)[1].split("ToolTip@ CreateSkillTooltip(SValue@ params, Skills::Skill@ skill, int lvl", 1)[0]
    assert "if (itemDef !is null)\n\t\tHWP::SkillInsights::DecorateItemSkill(tt, skill, record);" in live
    assert "else if (insightDef !is null" in live


def test_ranked_library_uses_definition_and_nonlibrary_has_no_live_fallback():
    rank = TOOLTIP.split("ToolTip@ CreateSkillTooltip(SValue@ params, Skills::Skill@ skill, int lvl", 1)[1].split("ToolTip@ CreateSkillTooltip(PlayerRecord@", 1)[0]
    assert "else if (itemDef.m_librarySkill && itemDef.m_plrSkill !is null)" in rank
    assert "HWP::SkillInsights::Decorate(tt, itemDef.m_plrSkill, lvl + 1, record);" in rank
    assert "DecorateItemSkill" not in rank
    provider = IMPACT.split("class SkillProvider :", 1)[1].split("string SkillText(", 1)[0]
    assert "DefinitionDamageText(definition, level, record)" in provider
