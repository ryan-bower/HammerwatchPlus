namespace GameLabImpactSkillSweep
{
	const uint MAX_DEFS = 4096;
	const uint MAX_RANKS = 16384;
	const uint PER_FRAME = 32;
	const uint MAX_FAILURES = 40;
	class Context
	{
		PlayerSkillDef@ def;
		string path;
		Context(PlayerSkillDef@ d, const string &in p) { @def = d; path = p; }
	}
	array<Context@> inventory;
	array<Context@> verify;
	bool truncated;
	uint ranks;
	uint failures;
	uint index;
	uint rank;
	uint nativeDone;
	uint projectedDone;
	bool active;
	PlayerRecord@ record;
	PlayerBase@ player;
	HWP::SkillInsights::Provider@ provider;

	void Add(array<Context@>@ target, PlayerSkillDef@ def, const string &in path, uint depth)
	{
		if (truncated) return;
		if (def is null || depth > 16 || target.length() >= MAX_DEFS || def.m_levelParams.isEmpty()) { truncated = true; return; }
		if (path.length() > 200 || def.m_id.length() > 100) { truncated = true; return; }
		for (uint i = 0; i < def.m_levelParams.length(); i++)
			if (def.m_levelParams[i] is null) { truncated = true; return; }
		if (def.m_levelSkillCost.isEmpty()) { truncated = true; return; }
		for (uint i = 0; i < def.m_descParams.length(); i++)
			if (def.m_descParams[i] is null || def.m_descParams[i].m_levels.length() < 2) { truncated = true; return; }
		if (ranks + def.m_levelParams.length() > MAX_RANKS) { truncated = true; return; }
		ranks += def.m_levelParams.length();
		target.insertLast(Context(def, path));
		for (uint i = 0; i < def.m_modSkills.length(); i++)
			Add(target, def.m_modSkills[i], path + "/m" + i, depth + 1);
	}

	void Enumerate(array<Context@>@ target)
	{
		target.resize(0);
		ranks = 0;
		for (uint i = 0; i < PlayerClass::Instances.length() && !truncated; i++)
		{
			auto cls = PlayerClass::Instances[i];
			if (cls is null) { truncated = true; return; }
			for (uint j = 0; j < cls.m_skillDefs.length() && !truncated; j++)
				Add(target, cls.m_skillDefs[j], "class:" + cls.m_id.length() + ":" + cls.m_id + "/s" + j, 0);
		}
		for (uint i = 0; i < Item::ItemSkillDef::Instances.length() && !truncated; i++)
		{
			auto item = Item::ItemSkillDef::Instances[i];
			if (item is null) { truncated = true; return; }
			if (item.m_plrSkill !is null) Add(target, item.m_plrSkill, "item:" + item.m_id.length() + ":" + item.m_id, 0);
		}
	}

	void Fail(const string &in message)
	{
		failures++;
		if (failures <= MAX_FAILURES) print("[impactsweep] {\"event\":\"fail\",\"message\":" + GameLabImpactCoverage::Quote(message) + "}");
	}

	bool Prefix(ToolTip@ tip, array<string>@ texts, uint blocks)
	{
		if (tip is null || tip.m_blocks is null || tip.m_blocks.m_blocks.length() < blocks) return false;
		for (uint i = 0; i < blocks; i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(tip.m_blocks.m_blocks[i]);
			if (block is null) { if (texts[i] != "<nontext>") return false; }
			else if (texts[i] == "<nontext>" || block.m_sText.findFirst(texts[i]) != 0) return false;
		}
		return true;
	}

	array<int>@ SkillValues(dictionary@ values, array<string>@ keys)
	{
		array<int> result;
		for (uint i = 0; i < keys.length(); i++)
		{
			int value = 0;
			values.get(keys[i], value);
			result.insertLast(value);
		}
		return result;
	}

	bool SameSkills(dictionary@ values, array<string>@ keys, array<int>@ before)
	{
		if (values.getKeys().length() != keys.length()) return false;
		for (uint i = 0; i < keys.length(); i++)
		{
			int value = 0;
			if (!values.get(keys[i], value) || value != before[i]) return false;
		}
		return true;
	}

	void Check(Context@ context, int requested)
	{
		auto def = context.def;
		array<SValue@> fetch = player.m_currSkillData;
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<Skills::Skill@> skills = player.m_skills;
		array<int64> counters;
		for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		int beforeRank = record.GetSkillLevel(def);
		float hp = record.hp, mana = record.mana;
		int attackPower = record.currStats.AttackPower, spellPower = record.currStats.SpellPower;
		auto pickedKeys = record.pickedSkills.getKeys();
		auto comboKeys = record.pickedComboSkills.getKeys();
		auto tempKeys = record.pickedTempSkills.getKeys();
		auto picked = SkillValues(record.pickedSkills, pickedKeys);
		auto combos = SkillValues(record.pickedComboSkills, comboKeys);
		auto temps = SkillValues(record.pickedTempSkills, tempKeys);
		int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
		auto live = player.GetSkill(def.m_idHash);
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		HWP::SkillInsights::Set(null);
		auto tip = CreateSkillTooltip(record, def, false);
		HWP::SkillInsights::Set(provider);
		player.m_currSkillData = fetch;
		bool ok = tip !is null && tip.m_blocks !is null && tip.m_blocks.m_blocks.length() > 0;
		array<string> texts;
		uint blocks = ok ? tip.m_blocks.m_blocks.length() : 0;
		string nativeText;
		for (uint i = 0; i < blocks; i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(tip.m_blocks.m_blocks[i]);
			texts.insertLast(block is null ? "<nontext>" : block.m_sText);
			if (block !is null) nativeText += block.m_sText;
		}
		ok = ok && !nativeText.isEmpty();
		if (requested == 1)
		{
			auto current = CreateSkillTooltip(record, def, false);
			player.m_currSkillData = fetch;
			ok = ok && Prefix(current, texts, blocks);
			if (current !is null) current.Cleanup();
			@HWP::ItemInsights::g_latest = latest;
			nativeDone++;
		}
		auto preview = HWP::ImpactTips::DefinitionPreview(def, requested, record);
		string description = provider.Describe(def, requested, record);
		ok = ok && preview !is null && !description.isEmpty();
		if (preview !is null)
		{
			ok = ok && !preview.classification.isEmpty() && !preview.reason.isEmpty() && preview.damage.length() == preview.labels.length();
			for (uint i = 0; i < preview.damage.length() && i < preview.labels.length(); i++)
			{
				string label = preview.labels[i];
				string line = Resources::GetString(".hwp.impacttips." + label, {{"damage", formatThousands(preview.damage[i], true)}});
				ok = ok && preview.damage[i] >= 0 && (label == "hit_direct" || label == "hit_projectile" || label == "hit_explosion" || label == "hit_tick" || label == "hit_destroyed" || label == "hit_projectile_effect")
					&& !line.isEmpty() && description.findFirst(line) >= 0;
			}
			if (!preview.damage.isEmpty()) ok = ok && description.findFirst(HWP::ImpactTips::Text("definition_scope")) >= 0;
		}
		ok = ok && description.findFirst("NaN") < 0;
		if (tip !is null) HWP::SkillInsights::Decorate(tip, def, requested, record);
		string decorated = GameLabImpactTips::TooltipText(tip);
		ok = ok && !description.isEmpty() && Prefix(tip, texts, blocks) && (decorated.findFirst(description) >= 0 || (!HWP::ItemInsights::g_detailsHint.isEmpty() && decorated.findFirst(HWP::ItemInsights::g_detailsHint) >= 0));
		ok = ok && beforeRank == record.GetSkillLevel(def) && live is player.GetSkill(def.m_idHash)
			&& counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash))
			&& hp == float(record.hp) && mana == float(record.mana) && attackPower == record.currStats.AttackPower && spellPower == record.currStats.SpellPower
			&& SameSkills(record.pickedSkills, pickedKeys, picked) && SameSkills(record.pickedComboSkills, comboKeys, combos) && SameSkills(record.pickedTempSkills, tempKeys, temps)
			&& fetch.length() == player.m_currSkillData.length() && equipment.length() == record.equipped.m_items.length() && skills.length() == player.m_skills.length();
		for (uint i = 0; i < fetch.length() && i < player.m_currSkillData.length(); i++) ok = ok && fetch[i] is player.m_currSkillData[i];
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++) ok = ok && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < skills.length() && i < player.m_skills.length(); i++) ok = ok && skills[i] is player.m_skills[i] && counters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId));
		if (tip !is null) tip.Cleanup();
		@HWP::ItemInsights::g_latest = latest;
		projectedDone++;
		print("[impactsweep] {\"event\":\"context\",\"path\":" + GameLabImpactCoverage::Quote(context.path)
			+ ",\"id\":" + GameLabImpactCoverage::Quote(def.m_id) + ",\"rank\":" + requested
			+ ",\"native_current_checked\":" + (requested == 1 ? "true" : "false")
			+ ",\"projected_provider_checked\":true,\"pass\":" + (ok ? "true" : "false") + "}");
		if (!ok) Fail(context.path + "/" + def.m_id + " rank=" + requested);
	}

	void Run(array<string>@ args)
	{
		if (active) { HWP::Commands::Reply("impactsweep FAIL: already active"); return; }
		@record = GetLocalPlayerRecord();
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		@provider = HWP::SkillInsights::g_provider;
		if (player is null || record.equipped is null || provider is null || !provider.Enabled()) { HWP::Commands::Reply("impactsweep FAIL: player, equipment or provider missing"); return; }
		truncated = false;
		Enumerate(inventory);
		uint expected = ranks;
		if (!truncated) Enumerate(verify);
		bool stable = !truncated && !inventory.isEmpty() && expected > 0 && expected == ranks && inventory.length() == verify.length();
		for (uint i = 0; stable && i < inventory.length(); i++) stable = inventory[i].def is verify[i].def && inventory[i].path == verify[i].path;
		if (!stable) { HWP::Commands::Reply("impactsweep FAIL: empty, truncated, unsafe or unstable inventory"); print("[impactsweep] {\"event\":\"refusal\",\"truncated\":" + (truncated ? "true" : "false") + "}"); return; }
		index = 0; rank = 1; failures = 0; nativeDone = 0; projectedDone = 0; active = true;
		print("[impactsweep] {\"event\":\"begin\",\"definitions\":" + inventory.length() + ",\"ranks\":" + expected + ",\"scope\":\"native current-rank definition tooltip; native bind fetch restored after construction; projected provider decoration only, not trainer rank parity or combat\"}");
		HWP::Commands::Reply("impactsweep READY: bounded frame sweep started");
	}

	void UpdateHost(int ms)
	{
		if (!active) return;
		if (GetLocalPlayerRecord() !is record || record.actor !is player || HWP::SkillInsights::g_provider !is provider) { active = false; Fail("player or provider changed"); print("[impactsweep] {\"event\":\"aborted\"}"); return; }
		for (uint work = 0; work < PER_FRAME && index < inventory.length(); work++)
		{
			Check(inventory[index], int(rank));
			rank++;
			if (rank > inventory[index].def.m_levelParams.length()) { index++; rank = 1; }
		}
		if (index != inventory.length()) return;
		active = false;
		uint expected = ranks;
		truncated = false;
		Enumerate(verify);
		bool stable = !truncated && expected == ranks && inventory.length() == verify.length();
		for (uint i = 0; stable && i < inventory.length(); i++) stable = inventory[i].def is verify[i].def && inventory[i].path == verify[i].path;
		bool ok = stable && failures == 0 && nativeDone == inventory.length() && projectedDone == ranks && ranks > 0;
		print("[impactsweep] {\"event\":\"end\",\"definitions\":" + inventory.length() + ",\"native_done\":" + nativeDone + ",\"expected_ranks\":" + ranks + ",\"projected_done\":" + projectedDone + ",\"failures\":" + failures + ",\"pass\":" + (ok ? "true" : "false") + "}");
	}

	void Init() { HWP::Commands::Register("impactsweep", ": sweep definition tooltip and projected provider", HWP::Commands::Handler(GameLabImpactSkillSweep::Run)); }
}
