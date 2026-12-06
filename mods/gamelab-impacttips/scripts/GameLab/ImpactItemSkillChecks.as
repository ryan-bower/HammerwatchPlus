namespace GameLabImpactItemSkill
{
	bool BlocksMatch(ToolTip@ baseline, ToolTip@ actual, bool appended)
	{
		if (baseline is null || actual is null || baseline.m_blocks is null || actual.m_blocks is null) return false;
		uint count = baseline.m_blocks.m_blocks.length();
		if (actual.m_blocks.m_blocks.length() != count + (appended ? 1 : 0)
			|| GameLabImpactTips::TooltipText(baseline).isEmpty()) return false;
		for (uint i = 0; i < count; i++)
		{
			auto before = cast<ScalableBlocks::TextBlock>(baseline.m_blocks.m_blocks[i]);
			auto after = cast<ScalableBlocks::TextBlock>(actual.m_blocks.m_blocks[i]);
			if ((before is null) != (after is null)) return false;
			if (before !is null && before.m_sText != after.m_sText) return false;
		}
		return true;
	}

	void Check(array<string>@ args)
	{
		PlayerRecord@ record = GetLocalPlayerRecord();
		PlayerBase@ player;
		if (record !is null) @player = cast<PlayerBase>(record.actor);
		HWP::SkillInsights::ItemSkillProvider@ provider = HWP::SkillInsights::g_itemSkillProvider;
		if (player is null || record.equipped is null || provider is null || !provider.Enabled())
		{
			HWP::Commands::Reply("impactitemskill FAIL: player, equipment or provider absent");
			return;
		}
		Equipment::Equipment@ main = record.equipped.m_items[EquippedItemsSlots::MainHand];
		Skills::Skill@ skill;
		uint matches = 0;
		for (uint i = 0; i < player.m_skillsItems.length(); i++)
		{
			Skills::Skill@ candidate = player.m_skillsItems[i];
			if (candidate is null || candidate.m_owner !is player || candidate.m_type != PlayerSkillType::MainHand
				|| main is null || candidate.m_equipmentSource !is main) continue;
			Item::ItemSkillDef@ def = Item::ItemSkillDef::Get(candidate.m_skillId);
			if (def is null || def.m_librarySkill) continue;
			@skill = candidate;
			matches++;
		}
		if (matches != 1 || skill is null)
		{
			HWP::Commands::Reply("impactitemskill FAIL: unique equipped main-hand item skill absent");
			return;
		}
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<SValue@> before = player.m_currSkillData;
		array<int64> counters;
		for (uint i = 0; i < player.m_skills.length(); i++)
			counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)));
		int64 itemCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		SValue@ params = Resources::GetSValue("gui/variable/itemtooltip_common.sval");
		HWP::SkillInsights::SetItemSkillProvider(null);
		ToolTip@ baseline = CreateSkillTooltip(params, skill);
		array<SValue@> nativeFetch = player.m_currSkillData;
		array<int64> nativeCounters;
		for (uint i = 0; i < player.m_skills.length(); i++)
			nativeCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)));
		int64 nativeItemCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		player.m_currSkillData = before;
		ToolTip@ disabled = CreateSkillTooltip(params, skill);
		bool disabledNative = BlocksMatch(baseline, disabled, false);
		player.m_currSkillData = before;
		HWP::SkillInsights::SetItemSkillProvider(provider);
		ToolTip@ enabled = CreateSkillTooltip(params, skill);
		bool fetchMatches = nativeFetch.length() == player.m_currSkillData.length();
		for (uint i = 0; fetchMatches && i < nativeFetch.length(); i++)
			fetchMatches = nativeFetch[i] is player.m_currSkillData[i];
		bool state = equipment.length() == record.equipped.m_items.length()
			&& counters.length() == player.m_skills.length() && nativeCounters.length() == counters.length()
			&& itemCounter == nativeItemCounter
			&& nativeItemCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++)
			state = state && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < counters.length() && i < player.m_skills.length() && i < nativeCounters.length(); i++)
			state = state && counters[i] == nativeCounters[i]
				&& nativeCounters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId));

		// The existing preview is a routing oracle, not an independent damage calculation.
		HWP::ImpactTips::HitDamagePreview preview(player, skill);
		preview.Read();
		bool positive = false;
		bool lines = preview.damage.length() == preview.labels.length();
		for (uint i = 0; i < preview.damage.length() && i < preview.labels.length(); i++)
		{
			string label = Resources::GetString(".hwp.impacttips." + preview.labels[i],
				{{"damage", formatThousands(preview.damage[i], true)}});
			lines = lines && GameLabImpactTips::TooltipHasLine(enabled, label);
			if (preview.damage[i] > 0) positive = true;
		}
		bool retained = BlocksMatch(baseline, enabled, true);
		bool guards = provider.Describe(null, record).isEmpty() && provider.Describe(skill, null).isEmpty();
		HWP::SkillInsights::DecorateItemSkill(null, skill, record);
		HWP::SkillInsights::DecorateItemSkill(baseline, null, record);
		HWP::SkillInsights::DecorateItemSkill(baseline, skill, null);
		guards = guards && BlocksMatch(baseline, enabled, true);
		fetchMatches = fetchMatches && nativeFetch.length() == player.m_currSkillData.length();
		for (uint i = 0; fetchMatches && i < nativeFetch.length(); i++)
			fetchMatches = nativeFetch[i] is player.m_currSkillData[i];
		state = state && nativeItemCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		for (uint i = 0; i < nativeCounters.length() && i < player.m_skills.length(); i++)
			state = state && nativeCounters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId));
		bool ok = disabledNative && retained && positive && lines && fetchMatches && state && guards;
		if (baseline !is null) baseline.Cleanup();
		if (disabled !is null) disabled.Cleanup();
		if (enabled !is null) enabled.Cleanup();
		player.m_currSkillData = before;
		HWP::SkillInsights::SetItemSkillProvider(provider);
		@HWP::ItemInsights::g_latest = latest;
		HWP::Commands::Reply(ok ? "impactitemskill PASS: equipped native item-skill routing and baseline retained"
			: "impactitemskill FAIL: disabled=" + disabledNative + " retained=" + retained + " positive=" + positive + " lines=" + lines
				+ " fetch=" + fetchMatches + " state=" + state + " guards=" + guards);
	}

	void Init()
	{
		HWP::Commands::Register("impactitemskill", ": check native equipped item skill tooltip", HWP::Commands::Handler(GameLabImpactItemSkill::Check));
	}
}
