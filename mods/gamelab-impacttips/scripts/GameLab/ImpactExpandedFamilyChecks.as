namespace GameLabImpactExpandedFamilyChecks
{
	int64 Expected(PlayerBase@ player, PlayerSkillDef@ def, int rank, int kind, int base, float factor)
	{
		auto stats = player.m_record.currStats;
		float mul = player.m_buffs.DamageMul() * stats.DamageMul;
		mul *= (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
		auto live = player.GetSkill(def.m_idHash);
		if (live !is null && player.m_record.GetSkillLevel(def) == rank) mul *= live.m_modDamageMul;
		if (kind == 0) return damage_round(base * mul * stats.PhysicalDamageMul);
		if (kind == 1) return damage_round(base * mul * stats.FireDamageMul);
		auto hand = stats.MainHand;
		return int64(damage_round(uint32(factor * hand.DamagePhysical) * mul * stats.PhysicalDamageMul))
			+ damage_round(uint32(factor * hand.DamageFire) * mul * stats.FireDamageMul)
			+ damage_round(uint32(factor * hand.DamageIce) * mul * stats.IceDamageMul)
			+ damage_round(uint32(factor * hand.DamageLightning) * mul * stats.LightningDamageMul)
			+ damage_round(uint32(factor * hand.DamagePoison) * mul * stats.PoisonDamageMul)
			+ damage_round(uint32(factor * hand.DamagePure) * mul * stats.PureDamageMul);
	}

	void Check(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		PlayerBase@ player;
		if (record !is null) @player = cast<PlayerBase>(record.actor);
		if (player is null || record.equipped is null) { HWP::Commands::Reply("impactexpanded FAIL: player absent"); return; }
		array<SValue@> fetch = player.m_currSkillData;
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<Skills::Skill@> skills = player.m_skills;
		array<int64> counters;
		for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		array<string> ids = {"berserker_leap", "blades_mortal_strike", "hwp_gladiator_barbed_net", "hwp_gladiator_whirl", "hwp_thief_caltrops", "hwp_witch_hunter_crows", "hwp_witch_hunter_ward"};
		array<int> leap = {120, 140, 170, 200, 240};
		array<float> strike = {2.0f, 2.5f, 3.5f, 4.5f, 6.0f};
		bool ok = true;
		uint diagnosticPackets = 0;
		for (uint i = 0; i < ids.length(); i++)
		{
			auto def = GameLabImpactFamilyChecks::Find(ids[i]);
			if (def is null || def.m_type != PlayerSkillType::Spell || def.m_levelParams.length() != 5)
			{ print("[impactexpanded] invalid definition " + ids[i]); ok = false; continue; }
			bool modifiersClear = true;
			for (uint m = 0; m < def.m_modSkills.length(); m++)
				if (record.GetSkillLevel(def.m_modSkills[m]) > 0) modifiersClear = false;
			int level = record.GetSkillLevel(def);
			auto live = player.GetSkill(def.m_idHash);
			int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
			for (int rank = 1; rank <= 5; rank++)
			{
				int kind = i == 6 ? 1 : (i == 1 || i == 3 ? 2 : 0);
				int base = i == 0 ? leap[rank - 1] : i == 2 ? 15 * (rank + 1) : i == 5 ? 20 * (rank + 1) : 10 * (rank + 1);
				float factor = i == 1 ? strike[rank - 1] : 1.25f + 0.25f * rank;
				int64 expected = Expected(player, def, rank, kind, base, factor);
				auto preview = HWP::ImpactTips::DefinitionPreview(def, rank, record);
				string label = i == 1 ? "hit_direct" : "hit_explosion";
				bool valid = modifiersClear && expected > 0 && preview !is null;
				if (valid) valid = preview.damage.length() == preview.labels.length() && preview.partial && preview.classification == "damage"
					&& preview.sourceId == def.m_idHash && preview.sourceType == def.m_type;
				if (valid) valid = preview.reason.findFirst(i == 0 ? "explosion intensity depends on position or targets" : i == 1 ? "chain applications" : "eligible actor") >= 0;
				if (valid && (live is null || level != rank)) valid = preview.reason.findFirst("base forecast: skill damage modifiers excluded") >= 0;
				bool found = false;
				if (preview !is null && preview.damage.length() == preview.labels.length())
					for (uint p = 0; p < preview.damage.length(); p++) if (preview.damage[p] == expected && preview.labels[p] == label) found = true;
				valid = valid && found;
				print("[impactexpanded] {\"id\":\"" + ids[i] + "\",\"rank\":" + rank + ",\"expected\":" + expected + ",\"label\":\"" + label + "\",\"ok\":" + (valid ? "true" : "false") + "}");
				if (!valid)
				{
					print("[impactexpanded] failure id=" + ids[i] + " rank=" + rank + " modifiersClear=" + modifiersClear + " level=" + level + " live=" + (live !is null) + " found=" + found + " expectedSource=" + def.m_idHash + " expectedType=" + int(def.m_type));
					if (preview is null) print("[impactexpanded] preview absent");
					else
					{
						print("[impactexpanded] classification=" + preview.classification + " partial=" + preview.partial + " source=" + preview.sourceId + " type=" + int(preview.sourceType) + " multiplier=" + preview.sourceMultiplier + " damageCount=" + preview.damage.length() + " labelCount=" + preview.labels.length() + " reason=" + preview.reason);
						for (uint p = 0; p < preview.damage.length() && p < 12 && diagnosticPackets < 16; p++)
						{
							print("[impactexpanded] packet=" + p + " damage=" + preview.damage[p] + " label=" + (p < preview.labels.length() ? preview.labels[p] : "<missing>"));
							diagnosticPackets++;
						}
					}
				}
				ok = ok && valid;
			}
			ok = ok && level == record.GetSkillLevel(def) && live is player.GetSkill(def.m_idHash)
				&& counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
		}
		print("[impactexpanded] {\"deferred\":[\"beasts_spirit_wolves\"],\"reason\":\"projectile owner and intensity not independently proven\"}");
		ok = ok && record.actor is player && fetch.length() == player.m_currSkillData.length()
			&& equipment.length() == record.equipped.m_items.length() && skills.length() == player.m_skills.length();
		for (uint i = 0; i < fetch.length() && i < player.m_currSkillData.length(); i++) ok = ok && fetch[i] is player.m_currSkillData[i];
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++) ok = ok && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < skills.length() && i < player.m_skills.length(); i++)
			ok = ok && skills[i] is player.m_skills[i] && counters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId));
		HWP::Commands::Reply(ok ? "impactexpanded PASS: seven IDs tested, one deferred" : "impactexpanded FAIL: see log");
	}

	void Init()
	{
		HWP::Commands::Register("impactexpanded", ": check independent family forecasts", HWP::Commands::Handler(GameLabImpactExpandedFamilyChecks::Check));
	}
}
