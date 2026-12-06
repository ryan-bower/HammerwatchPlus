namespace GameLabImpactSecondarySkill
{
	const uint LIMIT = 10000;
	PlayerRecord@ record;
	PlayerBase@ player;
	Equipment::Item@ equippedItem;
	array<Equipment::Equipment@> equipment;
	array<Equipment::Equipment@> inventory;
	array<Skills::Skill@> skills, itemSkills;
	array<SValue@> fetch;
	array<int64> counters, itemCounters;
	float hp, mana;

	string SkillId(Item::ItemSkillDef@ skill)
	{
		return skill is null ? "" : skill.m_id;
	}

	void Audit(array<string>@ args)
	{
		uint bases = Equipment::BaseItem::Instances.length();
		uint uniques = Equipment::UniqueEquipment::Instances.length();
		uint mods = Equipment::ItemModifier::Instances.length();
		if (bases + uniques + mods > LIMIT)
		{
			HWP::Commands::Reply("impactsecondaryaudit FAIL: registry limit exceeded");
			return;
		}
		uint pairedBases = 0, epicBases = 0, pairedUniques = 0, pairedMods = 0;
		for (uint i = 0; i < bases; i++)
		{
			auto item = Equipment::BaseItem::Instances[i];
			if (item.skill !is null && item.skill2 !is null) pairedBases++;
			if (item.skillEpic !is null && item.skill2Epic !is null) epicBases++;
			if (item.skill2 !is null || item.skill2Epic !is null)
				print("[impactsecondary] base=" + item.m_id + " primary=" + SkillId(item.skill)
					+ " secondary=" + SkillId(item.skill2) + " epic_primary=" + SkillId(item.skillEpic)
					+ " epic_secondary=" + SkillId(item.skill2Epic));
		}
		for (uint i = 0; i < uniques; i++)
		{
			auto item = Equipment::UniqueEquipment::Instances[i];
			if (item.m_skill !is null && item.m_skill2 !is null) pairedUniques++;
			if (item.m_skill2 !is null)
				print("[impactsecondary] unique=" + item.m_id + " primary=" + SkillId(item.m_skill)
					+ " secondary=" + SkillId(item.m_skill2));
		}
		for (uint i = 0; i < mods; i++)
		{
			auto item = Equipment::ItemModifier::Instances[i];
			if (item.skill !is null && item.skill2 !is null) pairedMods++;
			if (item.skill2 !is null)
				print("[impactsecondary] modifier=" + item.m_id + " primary=" + SkillId(item.skill)
					+ " secondary=" + SkillId(item.skill2));
		}
		HWP::Commands::Reply("impactsecondaryaudit complete: bases=" + bases + " paired=" + pairedBases
			+ " epic_paired=" + epicBases + " uniques=" + uniques + " paired=" + pairedUniques
			+ " modifiers=" + mods + " paired=" + pairedMods + "; metadata only");
	}

	bool StateUnchanged()
	{
		if (record is null || player is null || GetLocalPlayerRecord() !is record || record.actor !is player
			|| record.hp != hp || record.mana != mana || record.equipped.m_items.length() != equipment.length()
			|| record.equipInventory.m_items.length() != inventory.length() || player.m_currSkillData.length() != fetch.length()
			|| player.m_skills.length() != skills.length() || player.m_skillsItems.length() != itemSkills.length()) return false;
		for (uint i = 0; i < equipment.length(); i++) if (equipment[i] !is record.equipped.m_items[i]) return false;
		for (uint i = 0; i < inventory.length(); i++) if (inventory[i] !is record.equipInventory.m_items[i]) return false;
		for (uint i = 0; i < fetch.length(); i++) if (fetch[i] !is player.m_currSkillData[i]) return false;
		for (uint i = 0; i < skills.length(); i++)
			if (skills[i] !is player.m_skills[i] || counters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId))) return false;
		for (uint i = 0; i < itemSkills.length(); i++)
			if (itemSkills[i] !is player.m_skillsItems[i] || itemCounters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId))) return false;
		return true;
	}

	void Command(array<string>@ args)
	{
		if (args.length() != 1) { HWP::Commands::Reply("impactsecondary FAIL: expected equipped or tooltip"); return; }
		if (args[0] == "equipped")
		{
			@record = GetLocalPlayerRecord();
			@player = record is null ? null : cast<PlayerBase>(record.actor);
			@equippedItem = player is null || record.equipped is null ? null : cast<Equipment::Item>(record.equipped.m_items[EquippedItemsSlots::MainHand]);
			if (equippedItem is null || equippedItem.baseItem is null || record.equipInventory is null
				|| equippedItem.baseItem.m_id != "twohanded_shortbow_01" || equippedItem.GetQuality() != Item::Quality::Common
				|| SkillId(equippedItem.GetSkill()) != "attack_2h_shortbow"
				|| SkillId(equippedItem.GetSecondarySkill()) != "attack_2h_shortbow_secondary")
			{ HWP::Commands::Reply("impactsecondary FAIL: expected authored common shortbow pair"); return; }
			uint primary = 0, secondary = 0;
			for (uint i = 0; i < player.m_skillsItems.length(); i++)
			{
				auto skill = player.m_skillsItems[i];
				if (skill is null || skill.m_owner !is player || skill.m_equipmentSource !is equippedItem) continue;
				if (skill.m_id == "attack_2h_shortbow") primary++;
				if (skill.m_id == "attack_2h_shortbow_secondary") secondary++;
			}
			if (primary != 1 || secondary != 1) { HWP::Commands::Reply("impactsecondary FAIL: live item skill pair absent or ambiguous"); return; }
			equipment = record.equipped.m_items; inventory = record.equipInventory.m_items;
			skills = player.m_skills; itemSkills = player.m_skillsItems; fetch = player.m_currSkillData;
			hp = record.hp; mana = record.mana; counters.resize(0); itemCounters.resize(0);
			for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
			for (uint i = 0; i < itemSkills.length(); i++) itemCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId)));
			HWP::Commands::Reply("impactsecondary equipped PASS: authored pair and live owner/source identities");
			return;
		}
		if (args[0] == "tooltip")
		{
			auto gm = cast<BaseGameMode>(g_gameMode);
			auto tip = gm is null || gm.m_windowManager is null ? null : cast<ToolTip>(gm.m_windowManager.m_tooltip);
			if (equippedItem is null || tip is null || tip.m_blocks is null || tip.m_insightItem !is equippedItem
				|| tip !is HWP::ItemInsights::g_latest || !GameLabImpactUiSweep::CurrentTarget()
				|| GameLabImpactUiSweep::item !is equippedItem)
			{ HWP::Commands::Reply("impactsecondary FAIL: actual equipped hover tooltip absent"); return; }
			string first = Resources::GetString(equippedItem.GetSkill().m_name, g_tooltipColors);
			string second = Resources::GetString(equippedItem.GetSecondarySkill().m_name, g_tooltipColors);
			uint seen = 0;
			for (uint i = 0; i < tip.m_blocks.m_blocks.length(); i++)
			{
				auto block = cast<ScalableBlocks::SkillBlock>(tip.m_blocks.m_blocks[i]);
				if (block is null) continue;
				if (seen == 0 && block.m_sTitle == first && !first.isEmpty()) seen = 1;
				else if (seen == 1 && block.m_sTitle == second && !second.isEmpty()) seen = 2;
			}
			bool ok = seen == 2 && StateUnchanged() && GameLabImpactUiSweep::StateUnchanged();
			HWP::Commands::Reply(ok ? "impactsecondary tooltip PASS: actual paired skill titles and unchanged state"
				: "impactsecondary FAIL: titles or state seen=" + seen + " state=" + StateUnchanged());
			return;
		}
		HWP::Commands::Reply("impactsecondary FAIL: expected equipped or tooltip");
	}

	void Init()
	{
		HWP::Commands::Register("impactsecondaryaudit", ": inventory loaded secondary-skill definitions", HWP::Commands::Handler(GameLabImpactSecondarySkill::Audit));
		HWP::Commands::Register("impactsecondary", ": check equipped secondary skill and actual tooltip", HWP::Commands::Handler(GameLabImpactSecondarySkill::Command));
	}
}
