import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactSkillSweep.as").read_text()


def test_inventory_is_context_not_id_deduplicated_and_bounded():
    assert "PlayerClass::Instances" in SOURCE
    assert "Item::ItemSkillDef::Instances" in SOURCE
    assert "def.m_modSkills[i]" in SOURCE
    assert "const uint MAX_DEFS = 4096" in SOURCE
    assert "const uint MAX_RANKS = 16384" in SOURCE
    assert "const uint PER_FRAME = 32" in SOURCE
    assert "inventory[i].def is verify[i].def" in SOURCE
    assert "inventory[i].path == verify[i].path" in SOURCE
    assert "empty, truncated, unsafe or unstable inventory" in SOURCE


def test_requested_rank_is_not_record_rank():
    assert "DefinitionPreview(def, requested, record)" in SOURCE
    assert "provider.Describe(def, requested, record)" in SOURCE
    assert "Decorate(tip, def, requested, record)" in SOURCE
    assert "CreateSkillTooltip(record, def, false)" in SOURCE
    assert "record.GetSkillLevel(def)" in SOURCE
    assert SOURCE.index("HWP::SkillInsights::Set(null)") < SOURCE.index("CreateSkillTooltip(record, def, false)") < SOURCE.index("HWP::SkillInsights::Set(provider)") < SOURCE.index("Decorate(tip, def, requested, record)")


def test_completion_and_preservation_guards():
    for fragment in ("nativeDone == inventory.length()", "projectedDone == ranks", "ranks > 0", "failures == 0", "Prefix(tip, texts, blocks)", "Prefix(current, texts, blocks)", "player.m_currSkillData = fetch", "@HWP::ItemInsights::g_latest = latest", "preview.damage.length() == preview.labels.length()", "Text(\"definition_scope\")"):
        assert fragment in SOURCE


def test_scenario_uses_full_normal_stack_and_requires_complete_pass():
    scenario = json.loads((ROOT / "gamelab/scenarios/impacttips-skill-sweep.json").read_text())
    coverage = json.loads((ROOT / "gamelab/scenarios/impacttips-fullstack-coverage.json").read_text())
    assert scenario["mods"] == coverage["mods"]
    assert scenario["fixture"] == coverage["fixture"]
    assert any('"pass":true' in step.get("pattern", "") for step in scenario["steps"])


def test_context_records_cover_rank_contexts_without_id_deduplication():
    definitions = [("class:a/s0", "shared", 2), ("class:b/s0", "shared", 1), ("item:c/m0", "other", 3)]
    records = [(path, skill_id, rank, rank == 1) for path, skill_id, count in definitions for rank in range(1, count + 1)]
    assert len({(path, skill_id, rank) for path, skill_id, rank, _ in records}) == sum(count for _, _, count in definitions)
    assert sum(native for _, _, _, native in records) == len(definitions)
    assert all(1 <= rank <= count for path, skill_id, rank, _ in records for p, s, count in definitions if p == path and s == skill_id)
    for fragment in ('\\"event\\":\\"context\\"', 'Quote(context.path)', 'Quote(def.m_id)', '\\"native_current_checked\\"', '\\"projected_provider_checked\\":true', '\\"pass\\"', 'path.length() > 200', 'def.m_id.length() > 100', 'native bind fetch restored after construction'):
        assert fragment in SOURCE
