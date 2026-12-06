import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactTipsChecks.as"
SCENARIO = ROOT / "gamelab/scenarios/impacttips-trainer-context.json"


def test_hover_host_is_bounded_and_window_scoped():
    source = SOURCE.read_text()
    host = source.split("class GameLabImpactHoverHost", 1)[1].split("class GameLabImpactStressInspector", 1)[0]
    assert "int duration = 2500" in host
    assert "duration > 10000 ? 10000" in host
    assert "GetCurrentWindow() !is m_window" in host
    assert "trainerTarget !is m_target" in host
    assert "trainerGeneration != m_generation" in host
    assert "SetCursorPos" not in host
    assert "gm.m_currInput.MousePos = m_point" in host


def test_capture_uses_native_observer_and_fresh_generation():
    source = SOURCE.read_text()
    observer = source.split("void ObserveTrainer(int ms, bool paused)", 1)[1].split("void CheckNativeRanks", 1)[0]
    assert "trainerGeneration++" in source
    assert "trainerObserveMs = 5000" in source
    assert "trainerCaptureMs = 500" in source
    assert "m_input.m_hovering is trainerTarget" in observer
    assert "m_input.m_hovering !is trainerTarget" in observer
    assert "trainerDrift = true" in observer
    assert "rect.x + rect.z * 0.5f" in observer
    assert "rect.y + rect.w * 0.5f" in observer
    assert "trainerWindow.m_origin" in observer
    assert "vec2(int(desired.x), int(desired.y))" in observer
    assert "GameLabImpactHoverHost(point, 10000" in observer
    assert "[impacttrainer:capture-point] desired=" in observer
    assert "!TrainerTooltip(tip)" in observer
    assert "if (trainerPassed)" in observer
    assert 'array<string> args = {"capture"}' in observer
    assert "TrainerTooltip(tip) && oracle && unchanged" in source
    assert 'id == "fireball" && rank == 2' in source
    assert 'damage_round(90 * mul * record.currStats.FireDamageMul)' in source


def test_scenario_captures_between_real_hover_and_async_check():
    steps = json.loads(SCENARIO.read_text())["steps"]
    hover = next(i for i, step in enumerate(steps) if step["do"] == "hover")
    shot = next(i for i, step in enumerate(steps) if step["do"] == "shot")
    capture = next(i for i, step in enumerate(steps) if step.get("line") == "hwp impacttrainer capturecheck")
    assert hover < shot < capture
    assert steps[shot]["settle"] is False
    assert any(step["do"] == "sleep" and step["seconds"] == 0.2 for step in steps[hover:shot])
    assert any(step["do"] == "log_has" and "impacttrainer PASS:" in step["pattern"] for step in steps[hover:shot])
    assert any(step["do"] == "log_has" and "impacttrainer capturecheck PASS:" in step["pattern"] for step in steps[capture + 1:])


def test_bounded_contexts_default_and_state_guards():
    source = SOURCE.read_text()
    assert 'string id = prepare ? "fireball" : trainerId' in source
    assert 'int rank = prepare ? 2 : trainerRank' in source
    assert 'string expectedState = prepare ? "buyable" : trainerState' in source
    assert 'widget.m_lvl == rank - 1' in source
    assert 'matches != 1' in source and 'target.m_shopItem is null' in source
    assert 'target clipped' in source
    assert 'rank > int(def.m_levelParams.length())' in source
    assert 'rank > 64' in source and 'args[2] != "" + rank' in source
    assert 'record.playerClass.GetSkillDef(HashString(id))' in source
    assert 'provider.Describe(def, rank, record)' in source
    assert 'GameLabImpactSkillSweep::Prefix(tip, trainerBaseline, trainerOriginalBlocks)' in source
    assert 'player.m_currSkillData = trainerFetch' in source
    for guard in ('record.hp != trainerHp', 'record.mana != trainerMana',
                  'trainerEquipment[i] !is record.equipped.m_items[i]',
                  'trainerSkills[i] !is player.m_skills[i]', 'trainerCounters[i]',
                  'record.pickedSkills', 'record.pickedComboSkills', 'record.pickedTempSkills'):
        assert guard in source


def test_matrix_has_independent_marks_and_captures():
    steps = json.loads(SCENARIO.read_text())["steps"]
    prepares = [i for i, s in enumerate(steps) if s.get("line", "").startswith("hwp impacttrainer prepare")]
    matrix = [("fireball", 1, "owned", 0), ("fireball", 2, "buyable", 1),
              ("wiz_magic_missiles", 1, "owned", 0), ("wiz_magic_missiles", 2, "buyable", 1),
              ("fireball", 3, "unavailable", 2), ("fireball", 5, "buyable", 4),
              ("fireball", 5, "owned", 4)]
    assert len(prepares) == len(matrix)
    for index, (skill, rank, state, n) in enumerate(matrix):
        start = prepares[index]
        end = prepares[index + 1] if index + 1 < len(prepares) else len(steps)
        group = steps[start:end]
        assert steps[start - 1]["do"] == "mark"
        assert any(s.get("widget") == skill and s.get("n") == n for s in group)
        context = f"{skill} rank={rank} state={state}"
        observer = next(s for s in group if s.get("pattern") == f"impacttrainer PASS: {context}")
        assert observer["since"] == steps[start - 1]["name"]
        shot = next(i for i, s in enumerate(group) if s["do"] == "shot")
        assert group[shot - 1] == {"do": "sleep", "seconds": 0.2}
        assert group[shot]["settle"] is False
        capture = next(i for i, s in enumerate(group) if s.get("line") == "hwp impacttrainer capturecheck")
        assert shot < capture and group[capture - 1]["do"] == "mark"
        result = next(s for s in group if s.get("pattern") == f"impacttrainer capturecheck PASS: {context}")
        assert result["since"] == group[capture - 1]["name"]


def test_higher_rank_setup_precedes_snapshots_and_reopens_trainer():
    steps = json.loads(SCENARIO.read_text())["steps"]
    assert any(s.get("verb") == "shoplevel" and s["args"][-1] == "4" for s in steps)
    upgrades = [i for i, s in enumerate(steps) if s.get("verb") == "skillup"]
    assert [steps[i]["args"] for i in upgrades] == [["fireball", 3], ["fireball", 1]]
    for i in upgrades:
        assert any(s.get("key") == "escape" for s in steps[max(0, i - 3):i])
        assert steps[i]["expect"]["taken"] == steps[i]["args"][1]
        assert steps[i + 1]["bot"] == "use_unit"


def test_native_and_provider_purity_remain_independent():
    source = SOURCE.read_text()
    assert 'native_fetch_unchanged=' in source
    assert 'provider_fetch_unchanged=' in source
    assert 'if (!nativeFetchUnchanged)' in source
    assert 'if (!TrainerState(record, player) || trainerExpected.isEmpty())' in source
    assert 'ShowTooltip(' not in source.split('void CheckTrainer', 1)[1].split('void CheckNativeRanks', 1)[0]
