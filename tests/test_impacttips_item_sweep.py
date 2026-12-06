import json
import re
from pathlib import Path
from xml.etree import ElementTree


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactItemSweep.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-item-sweep.json"


def test_bounded_loaded_item_partition():
    source = SOURCE.read_text()
    for registry in ("Equipment::UniqueEquipment", "Item::SimpleItem", "Item::Trinket", "Item::Valuable"):
        assert registry + "::Instances" in source
    assert "const uint LIMIT = 4096" in source
    assert "const uint PER_FRAME = 8" in source
    assert "Equipment::BaseItem::Instances" in source
    assert "generator.GenerateItem(base)" in source
    assert "generator.VerifyItem(base, qualities[q])" in source
    assert "base_setup_failed" in source
    assert 'rolled.IsValid()' in source
    assert '\\"modifiers\\"' in source
    assert source.index("GenerateBaseItems();") < source.index("active = true;")
    assert "synthetic-self" in source
    assert "CreateItemTooltip(" in source
    assert "CreateCompareItemTooltip(" in source
    assert "secondary skill without primary" in source
    for forbidden in (".Apply(", ".Spawn(", ".Initialize(", "randi("):
        assert forbidden not in source
    assert source.count(".Finalize(") == 1


def test_scenario_requires_complete_partition():
    scenario = json.loads(SCENARIO.read_text())
    steps = scenario["steps"]
    assert any(step.get("line") == "hwp impactitems" for step in steps)
    assert "Generation consumes RNG" in scenario["about"]
    end = next(step["pattern"] for step in steps if "partition_pass" in step.get("pattern", ""))
    assert "base_checked" in end and end.count("242") == 3
    assert "failures" in end and "truncated" in end and "true" in end


def test_failed_base_families_are_conditional_not_unhandled_quality():
    joints = (ROOT / "mods/farming/tweak/hwp/equipment_joints.sval").read_text()
    blocks = re.findall(r"%block (Joint(?:MH)?) (\w+) ([1-5]) \d+", joints)
    ids = {f"hwp_joint_{'mh_' if kind == 'JointMH' else ''}{strain}_{stage}"
           for kind, strain, stage in blocks}
    assert len(ids) == 40
    assert joints.count('<string name="quality">common</string>') == 2
    assert joints.count('<s>hwp_joint_never_drops</s>') == 2
    assert joints.count('<int name="ilvl-max">999</int>') == 2
    text = (ROOT / "mods/fishing/tweak/hwp/fishing_items.sval").read_text()
    fish = ElementTree.fromstring(text[text.index("<array>"):])
    records = {}
    for entry in fish.findall("dict"):
        fields = {node.get("name"): node.text for node in entry if node.tag in ("string", "int")}
        records[fields["id"]] = (fields["quality"], int(fields["ilvl"]))
        assert entry.find("array[@name='conditionals']/a/s").text == "false"
    assert records == {
        "hwp_fish_perch": ("common", 1), "hwp_fish_carp": ("common", 1),
        "hwp_fish_trout": ("common", 5), "hwp_fish_pike": ("common", 5),
        "hwp_fish_salmon": ("uncommon", 10), "hwp_fish_sturgeon": ("uncommon", 10),
        "hwp_fish_golden_carp": ("rare", 15), "hwp_fish_abyssal_eel": ("rare", 15),
    }
    source = SOURCE.read_text()
    assert "VerifyItem global conditional rejected" in source
    assert "tooltipFailures" in source and "baseGenerated == Equipment::BaseItem::Instances.length()" in source
    whitelist = source[source.index("string NonDropFactory"):source.index("Equipment::Item@ MakeNonDrop")]
    strains = re.search(r'array<string> strains = \{([^}]+)\}', whitelist).group(1)
    strain_names = re.findall(r'"([^"]+)"', strains)
    whitelist_joints = {f"hwp_joint_{hand}{strain}_{stage}" for strain in strain_names
                        for hand in ("", "mh_") for stage in range(1, 6)}
    whitelist_fish = set(re.findall(r'"(hwp_fish_[^"]+)"', whitelist))
    assert whitelist_joints == ids and whitelist_fish == set(records)
    assert "!CheckGlobalConditionals(base.m_conditionals)" in source
    assert "qualities[q] == base.quality" in source
    assert "baseChecked == baseGenerated" in source
    assert "variantsChecked == variantsGenerated" in source
    assert '"base:" + base.m_id + "/q" + int(qualities[q])' in source
    assert "checkedBases.exists(baseKeys[i])" in source
    assert "quality_not_applicable" in source and "setup_variant_fail" in source
    assert "ModifierDiagnostics(generator, base, rolled, level)" in source
    assert "vanilla_required_count" in source and "remaining_pool_common_uncommon_rare_epic" in source
    assert "failures++; reason = error" in source
    assert "qualities[q] == Item::Quality::Rare) level = max(10, level)" in source
    assert len({f"base:example/q{q}" for q in (1, 2)}) == 2
    factory = source[source.index("Equipment::Item@ MakeNonDrop"):source.index("void GenerateBaseItems")]
    assert "GenerateItemMods(item, level, null)" in factory
    assert "item.Finalize(randf(), level, 0, null, null)" in factory


def test_fullstack_generator_may_exceed_native_validity_count():
    native = (ROOT / "gamecode/sdk/hoh2/scripts/Items/Equipment.as").read_text()
    generator = (ROOT / "mods/affixes/scripts/Items/EquipmentGenerator.as").read_text()
    extra = (ROOT / "mods/affixes/scripts/HWP/Affixes/Affixes.as").read_text()
    assert "int(mods.length()) == EquipmentModifiersPerQuality(quality)" in native
    assert "HWP::Affixes::RollExtra(this, item, ilvl, modTags)" in generator
    assert "item.mods.insertLast(pool[idx].itemMod)" in extra
    assert "item.quality != Item::Quality::Rare && item.quality != Item::Quality::Epic" in extra
    source = SOURCE.read_text()
    assert "bool nativeValid = rolled.IsValid()" in source
    assert "!nativeValid && !shape.valid" in source
    assert 'gm.m_modules[i].m_id == "hwp-affixes"' in source
    assert 'GetBool("affixes.enabled", true)' in source
    assert 'GetInt("affixes.chance", 25) > 0' in source
    assert 'hwp_affix_extras' in source
    check = source[source.index("void Check("):source.index("string NonDropFactory")]
    for field in ("native_valid", "hwp_affix_shape_valid", "stat_tier", "rare_tier", "epic_tier", "skill_mods"):
        assert field in check
        assert f'\\"{field}\\":null' in check


def test_hwp_shape_models():
    def shape(quality, tiers, ids, groups, skills, *, loaded=True, enabled=True, chance=25, base_skill=False):
        if not len(tiers) == len(ids) == len(groups) == len(skills):
            return False
        stat, rare, epic = (tiers.count("stat"), tiers.count("rare"), tiers.count("epic"))
        required = 2 if quality == "rare" else 3
        count = len(tiers)
        order_ok = (tiers[:2] == ["stat", "rare"]
                    and (quality != "epic" or tiers[2:3] == ["epic"])
                    and all(t in ("rare", "epic") for t in tiers[required:])
                    and all(t != "rare" for t in tiers[required + 1:]))
        skill_ok = not (base_skill and any(skills)) and not any(
            skills[i] and any(skills[:i]) for i in range(required, len(skills)))
        return (loaded and enabled and chance > 0 and quality in ("rare", "epic")
                and all(ids) and len(ids) == len(set(ids)) == count
                and len([g for g in groups if g]) == len(set(g for g in groups if g))
                and stat == 1 and 1 <= rare <= 2
                and (epic == 0 if quality == "rare" else 1 <= epic <= 2)
                and stat + rare + epic == count and 1 <= count - required <= (1 if quality == "rare" else 2)
                and order_ok and skill_ok)

    assert shape("rare", ["stat", "rare", "rare"], ["a", "b", "c"], [0, 1, 2], [0, 0, 0])
    assert shape("epic", ["stat", "rare", "epic", "rare"], list("abcd"), [0, 1, 2, 3], [0, 0, 0, 0])
    assert shape("epic", ["stat", "rare", "epic", "epic"], list("abcd"), [0, 1, 2, 3], [0, 0, 0, 0])
    assert shape("epic", ["stat", "rare", "epic", "rare", "epic"], list("abcde"), [0, 1, 2, 3, 4], [0, 0, 0, 0, 0])
    assert not shape("rare", ["rare"] * 3, list("abc"), [0, 1, 2], [0, 0, 0])
    assert not shape("rare", ["stat"] + ["rare"] * 3, list("abcd"), [0, 1, 2, 3], [0, 0, 0, 0])
    assert not shape("rare", ["stat", "rare", "other"], list("abc"), [0, 1, 2], [0, 0, 0])
    assert not shape("rare", ["stat", "rare", "rare"], ["a", "b", "b"], [0, 1, 2], [0, 0, 0])
    assert not shape("rare", ["stat", "rare", "rare"], ["a", "b", ""], [0, 1, 2], [0, 0, 0])
    assert not shape("rare", ["stat", "rare", None], ["a", "b", None], [0, 1, 0], [0, 0, 0])
    assert not shape("rare", ["rare", "stat", "rare"], list("abc"), [0, 1, 2], [0, 0, 0])
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1], [0, 0, 0])
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 2], [0, 0, 0], loaded=False)
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 2], [0, 0, 0], enabled=False)
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 2], [0, 0, 0], chance=0)
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 1], [0, 0, 0])
    assert not shape("epic", ["stat", "rare", "rare", "rare"], list("abcd"), [0, 1, 2, 3], [0, 0, 0, 0])
    assert not shape("epic", ["stat", "rare", "epic", "epic", "rare"], list("abcde"), [0, 1, 2, 3, 4], [0, 0, 0, 0, 0])
    assert not shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 2], [0, 1, 0], base_skill=True)
    assert shape("rare", ["stat", "rare", "rare"], list("abc"), [0, 1, 2], [0, 0, 1])
    assert shape("epic", ["stat", "rare", "epic", "rare"], list("abcd"), [0, 1, 2, 3], [1, 1, 0, 0])
    assert not shape("epic", ["stat", "rare", "epic", "rare"], list("abcd"), [0, 1, 2, 3], [1, 0, 0, 1])
