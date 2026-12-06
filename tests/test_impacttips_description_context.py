from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DESCRIPTION = ROOT / "mods/hwplib/scripts/GUI/PlayerMenu/Modifications.as"
CHECKS = ROOT / "mods/gamelab-impacttips/scripts/GameLab/ImpactTipsChecks.as"


def test_description_restores_fetch_after_both_native_resolutions():
    source = DESCRIPTION.read_text().split("void AppendSkillDesc(", 1)[1]
    null_branch, player_branch = source.split("\n\telse\n\t{", 1)
    player_branch = player_branch.split("\n\t}", 1)[0]
    assert "player.m_currSkillData" not in null_branch
    assert "Resources::GetString(skillDef.m_description, g_bookColors, descParams)" in null_branch
    steps = [
        "array<SValue@> previous = player.m_currSkillData;",
        "player.PrepareSkillFetchData(skillDef.m_idHash);",
        "desc.Append(Resources::GetString(player.m_unit, skillDef.m_description, g_bookColors, descParams));",
        "desc.Append(Resources::GetString(player.m_unit, paramsStr.String()));",
        "player.m_currSkillData = previous;",
    ]
    positions = [player_branch.index(step) for step in steps]
    assert positions == sorted(positions)


def test_trainer_checks_native_before_cleanup_and_provider_independently():
    source = CHECKS.read_text().split("void CheckTrainer(", 1)[1]
    native = source.index("bool nativeFetchUnchanged")
    native_check = source.index("if (!nativeFetchUnchanged)", native)
    restore = source.index("player.m_currSkillData = trainerFetch;", native)
    provider = source.index("trainerExpected = provider.Describe", restore)
    provider_check = source.index("bool providerFetchUnchanged", provider)
    state_check = source.index("if (!TrainerState(record, player)", provider_check)
    assert native < native_check < restore < provider < provider_check < state_check
    assert '"impacttrainer FAIL: native baseline changed fetch context"' in source
    assert '"[impacttrainer:prepare] native_fetch_unchanged="' in source
    assert '"[impacttrainer:prepare] provider_fetch_unchanged="' in source
    assert "trainerFetch[i] !is player.m_currSkillData[i]" in source[native:native_check]
    assert "trainerFetch[i] !is player.m_currSkillData[i]" in source[provider_check:state_check]


def test_fetch_comparison_requires_same_handles_not_equal_values():
    def unchanged(before, after):
        return len(before) == len(after) and all(a is b for a, b in zip(before, after))

    first, second = [1], [1]
    assert first == second and first is not second
    assert unchanged([first, None], [first, None])
    assert not unchanged([first], [second])
    assert not unchanged([first], [first, None])
    assert not unchanged([None], [first])
