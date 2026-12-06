namespace GameLabImpactFamilyChecks
{
	class RegistrySearch
	{
		uint visits = 0;

		PlayerSkillDef@ FindIn(PlayerSkillDef@ def, const string &in id, uint depth)
		{
			if (def is null || depth > 8 || visits >= 4096) return null;
			visits++;
			if (def.m_id == id) return def;
			for (uint i = 0; i < def.m_modSkills.length() && visits < 4096; i++)
			{
				auto found = FindIn(def.m_modSkills[i], id, depth + 1);
				if (found !is null) return found;
			}
			return null;
		}
	}

	PlayerSkillDef@ Find(const string &in id)
	{
		RegistrySearch search;
		for (uint i = 0; i < PlayerClass::Instances.length() && search.visits < 4096; i++)
		{
			auto cls = PlayerClass::Instances[i];
			if (cls is null) continue;
			for (uint j = 0; j < cls.m_skillDefs.length() && search.visits < 4096; j++)
			{
				auto found = search.FindIn(cls.m_skillDefs[j], id, 0);
				if (found !is null) return found;
			}
		}
		for (uint i = 0; i < Item::ItemSkillDef::Instances.length() && search.visits < 4096; i++)
		{
			auto item = Item::ItemSkillDef::Instances[i];
			if (item is null) continue;
			auto found = search.FindIn(item.m_plrSkill, id, 0);
			if (found !is null) return found;
		}
		return null;
	}

	int64 Expected(PlayerBase@ player, const string &in id, int rank)
	{
		auto stats = player.m_record.currStats;
		float mul = player.m_buffs.DamageMul() * stats.DamageMul;
		// PlayerSkillDef defaults an omitted type to Spell, including Celestial Orbs.
		mul *= (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
		if (id == "ran_trap")
			return damage_round((rank == 1 ? 60 : 80) * mul * stats.PhysicalDamageMul);
		if (id == "celestial_orbs")
			return damage_round((rank == 1 ? 20 : 25) * mul * stats.FireDamageMul);
		float factor = rank == 1 ? 3.0f : 4.0f;
		auto main = stats.MainHand;
		auto off = stats.OffHand;
		return int64(damage_round((uint32(factor * main.DamagePhysical) + uint32(factor * off.DamagePhysical)) * mul * stats.PhysicalDamageMul))
			+ damage_round((uint32(factor * main.DamageFire) + uint32(factor * off.DamageFire)) * mul * stats.FireDamageMul)
			+ damage_round((uint32(factor * main.DamageIce) + uint32(factor * off.DamageIce)) * mul * stats.IceDamageMul)
			+ damage_round((uint32(factor * main.DamageLightning) + uint32(factor * off.DamageLightning)) * mul * stats.LightningDamageMul)
			+ damage_round((uint32(factor * main.DamagePoison) + uint32(factor * off.DamagePoison)) * mul * stats.PoisonDamageMul)
			+ damage_round((uint32(factor * main.DamagePure) + uint32(factor * off.DamagePure)) * mul * stats.PureDamageMul);
	}

	void Check(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		PlayerBase@ player;
		if (record !is null) @player = cast<PlayerBase>(record.actor);
		if (player is null) { HWP::Commands::Reply("impactfamily FAIL: player absent"); return; }
		array<string> ids = {"ran_trap", "celestial_orbs", "hwp_fs_snipe", "ran_trap_frost", "celestial_orbs_plentiful_orbs", "hwp_fs_snipe_pierce"};
		bool ok = true;
		for (uint i = 0; i < ids.length(); i++)
		{
			auto def = Find(ids[i]);
			int picked = 0, combo = 0, temporary = 0;
			if (!record.pickedSkills.get(ids[i], picked)) picked = 0;
			if (!record.pickedComboSkills.get(ids[i], combo)) combo = 0;
			if (!record.pickedTempSkills.get(ids[i], temporary)) temporary = 0;
			uint ranks = 0;
			bool live = false;
			if (def !is null)
			{
				ranks = def.m_levelParams.length();
				live = player.GetSkill(def.m_idHash) !is null;
			}
			if (def is null || ranks < 2 || live || picked > 0 || combo > 0 || temporary > 0)
			{
				print("[impactfamily] " + ids[i] + " missing=" + (def is null) + " ranks=" + ranks
					+ " live=" + live + " picked=" + picked + " combo=" + combo + " temporary=" + temporary);
				ok = false;
				continue;
			}
			for (int rank = 1; rank <= 2; rank++)
			{
				array<SValue@> fetch = player.m_currSkillData;
				int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
				auto preview = HWP::ImpactTips::DefinitionPreview(def, rank, record);
				bool restored = fetch.length() == player.m_currSkillData.length();
				for (uint j = 0; restored && j < fetch.length(); j++) restored = fetch[j] is player.m_currSkillData[j];
				restored = restored && counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
				bool valid = preview !is null && restored;
				if (valid) valid = preview.damage.length() == preview.labels.length();
				if (valid && i < 3)
				{
					int64 expected = Expected(player, ids[i], rank);
					string label = "hit_projectile";
					if (i == 0) label = "hit_explosion";
					if (i == 1) label = "hit_direct";
					bool found = false;
					for (uint j = 0; j < preview.damage.length(); j++)
						if (preview.damage[j] == expected && preview.labels[j] == label) found = true;
					valid = expected > 0 && found && preview.partial && preview.classification == "damage"
						&& preview.reason.findFirst("base forecast: skill damage modifiers excluded") >= 0;
					print("[impactfamily] " + ids[i] + " rank=" + rank + " expected=" + expected + " label=" + label + " found=" + found + " restored=" + restored);
				}
				else if (valid)
				{
					valid = preview.partial && preview.classification == "conditional" && preview.damage.isEmpty()
						&& preview.reason.findFirst("no standalone cast") >= 0;
					print("[impactfamily] " + ids[i] + " rank=" + rank + " conditional=" + valid + " restored=" + restored);
				}
				ok = ok && valid;
			}
		}
		HWP::Commands::Reply(ok ? "impactfamily PASS: definition forecasts and state restoration" : "impactfamily FAIL: see log");
	}

	void Init()
	{
		HWP::Commands::Register("impactfamily", ": check loaded family definition forecasts", HWP::Commands::Handler(GameLabImpactFamilyChecks::Check));
	}
}
