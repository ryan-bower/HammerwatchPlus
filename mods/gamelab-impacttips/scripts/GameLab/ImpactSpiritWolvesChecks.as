namespace GameLabImpactSpiritWolvesChecks
{
	void Check(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		PlayerBase@ player;
		if (record !is null) @player = cast<PlayerBase>(record.actor);
		if (player is null || record.equipped is null) { HWP::Commands::Reply("impactwolves FAIL: player absent"); return; }
		auto def = GameLabImpactFamilyChecks::Find("beasts_spirit_wolves");
		if (def is null || def.m_type != PlayerSkillType::Spell || def.m_levelParams.length() != 5)
		{ HWP::Commands::Reply("impactwolves FAIL: definition absent or invalid"); return; }
		array<SValue@> fetch = player.m_currSkillData;
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<Skills::Skill@> skills = player.m_skills;
		array<int64> counters;
		for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		auto pickedKeys = record.pickedSkills.getKeys();
		auto comboKeys = record.pickedComboSkills.getKeys();
		auto tempKeys = record.pickedTempSkills.getKeys();
		auto picked = GameLabImpactSkillSweep::SkillValues(record.pickedSkills, pickedKeys);
		auto combos = GameLabImpactSkillSweep::SkillValues(record.pickedComboSkills, comboKeys);
		auto temps = GameLabImpactSkillSweep::SkillValues(record.pickedTempSkills, tempKeys);
		float hp = record.hp, mana = record.mana;
		int level = record.GetSkillLevel(def);
		auto live = player.GetSkill(def.m_idHash);
		int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
		bool modifiersClear = true;
		for (uint i = 0; i < def.m_modSkills.length(); i++) if (record.GetSkillLevel(def.m_modSkills[i]) > 0) modifiersClear = false;
		array<int> bases = {60, 70, 80, 90, 100};
		bool ok = true;
		for (int rank = 1; rank <= 5; rank++)
		{
			auto stats = record.currStats;
			float mul = player.m_buffs.DamageMul() * stats.DamageMul;
			mul *= (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
			if (live !is null && level == rank) mul *= live.m_modDamageMul;
			int64 expected = int64(damage_round(bases[rank - 1] * mul * stats.PhysicalDamageMul))
				+ damage_round(bases[rank - 1] * mul * stats.IceDamageMul);
			auto preview = HWP::ImpactTips::DefinitionPreview(def, rank, record);
			uint count = preview is null ? 0 : preview.damage.length();
			string classification = preview is null ? "missing" : preview.classification;
			bool found = false;
			if (preview !is null && preview.damage.length() == preview.labels.length())
				for (uint p = 0; p < preview.damage.length(); p++) if (preview.labels[p] == "hit_explosion" && preview.damage[p] == expected) found = true;
			bool valid = modifiersClear && expected > 0 && preview !is null && found;
			if (valid) valid = preview.partial && !preview.reason.isEmpty() && preview.classification == "damage"
				&& preview.sourceId == def.m_idHash && preview.sourceType == def.m_type;
			if (valid && (live is null || level != rank)) valid = preview.reason.findFirst("base forecast: skill damage modifiers excluded") >= 0;
			print("[impactwolves] {\"rank\":" + rank + ",\"expected\":" + expected + ",\"packetCount\":" + count + ",\"label\":\"hit_explosion\",\"classification\":\"" + classification + "\",\"pass\":" + (valid ? "true" : "false") + "}");
			if (!valid)
			{
				print("[impactwolves] failure rank=" + rank + " modifiersClear=" + modifiersClear + " level=" + level + " live=" + (live !is null) + " found=" + found);
				if (preview !is null)
				{
					print("[impactwolves] partial=" + preview.partial + " reason=" + preview.reason + " labels=" + preview.labels.length());
					for (uint p = 0; p < preview.damage.length() && p < 8; p++)
						print("[impactwolves] packet=" + p + " damage=" + preview.damage[p] + " label=" + (p < preview.labels.length() ? preview.labels[p] : "<missing>"));
				}
			}
			ok = ok && valid;
		}
		ok = ok && record.actor is player && hp == float(record.hp) && mana == float(record.mana)
			&& level == record.GetSkillLevel(def) && live is player.GetSkill(def.m_idHash)
			&& counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash))
			&& GameLabImpactSkillSweep::SameSkills(record.pickedSkills, pickedKeys, picked)
			&& GameLabImpactSkillSweep::SameSkills(record.pickedComboSkills, comboKeys, combos)
			&& GameLabImpactSkillSweep::SameSkills(record.pickedTempSkills, tempKeys, temps)
			&& fetch.length() == player.m_currSkillData.length() && equipment.length() == record.equipped.m_items.length() && skills.length() == player.m_skills.length();
		for (uint i = 0; i < fetch.length() && i < player.m_currSkillData.length(); i++) ok = ok && fetch[i] is player.m_currSkillData[i];
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++) ok = ok && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < skills.length() && i < player.m_skills.length(); i++) ok = ok && skills[i] is player.m_skills[i] && counters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId));
		HWP::Commands::Reply(ok ? "impactwolves PASS: five ranks" : "impactwolves FAIL: see log");
	}

	void Init()
	{
		HWP::Commands::Register("impactwolves", ": check spirit wolves per-hit forecasts", HWP::Commands::Handler(GameLabImpactSpiritWolvesChecks::Check));
	}
}
