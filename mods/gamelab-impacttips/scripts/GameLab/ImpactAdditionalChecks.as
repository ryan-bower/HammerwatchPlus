namespace GameLabImpactAdditionalChecks
{
	float Multiplier(PlayerBase@ player, PlayerSkillDef@ def, int rank)
	{
		auto live = player.GetSkill(def.m_idHash);
		return live !is null && player.m_record.GetSkillLevel(def) == rank ? live.m_modDamageMul : 1.0f;
	}

	int64 Expected(PlayerBase@ player, int physical, int fire, int pure, float source)
	{
		auto stats = player.m_record.currStats;
		float mul = player.m_buffs.DamageMul() * stats.DamageMul * source;
		mul *= (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
		return int64(damage_round(physical * mul * stats.PhysicalDamageMul))
			+ damage_round(fire * mul * stats.FireDamageMul)
			+ damage_round(pure * mul * stats.PureDamageMul);
	}

	bool Has(HWP::ImpactTips::HitDamagePreview@ preview, int64 expected, const string &in label)
	{
		if (preview is null || preview.damage.length() != preview.labels.length()) return false;
		for (uint i = 0; i < preview.damage.length(); i++)
			if (preview.damage[i] == expected && preview.labels[i] == label) return true;
		return false;
	}

	void Check(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		PlayerBase@ player;
		if (record !is null) @player = cast<PlayerBase>(record.actor);
		if (player is null || record.equipped is null) { HWP::Commands::Reply("impactadditional FAIL: player absent"); return; }
		array<SValue@> fetch = player.m_currSkillData;
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<Skills::Skill@> skills = player.m_skills;
		array<int64> counters;
		for (uint i = 0; i < skills.length(); i++)
			counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		array<string> ids = {"wiz_meteor", "hwp_sor_blink"};
		bool ok = true;
		for (uint i = 0; i < ids.length(); i++)
		{
			auto def = GameLabImpactFamilyChecks::Find(ids[i]);
			if (def is null || def.m_levelParams.length() < 2) { print("[impactadditional] missing " + ids[i]); ok = false; continue; }
			int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
			int level = record.GetSkillLevel(def);
			auto live = player.GetSkill(def.m_idHash);
			for (int rank = 1; rank <= 2; rank++)
			{
				int base = i == 0 ? (rank == 1 ? 100 : 125) : (rank == 1 ? 25 : 30);
				int64 expected = Expected(player, i == 0 ? base : 0, i == 0 ? base : 0, i == 1 ? base : 0, Multiplier(player, def, rank));
				auto preview = HWP::ImpactTips::DefinitionPreview(def, rank, record);
				bool valid = expected > 0 && Has(preview, expected, i == 0 ? "hit_explosion" : "hit_direct")
					&& preview.partial && preview.classification == "damage"
					&& preview.reason.findFirst(i == 0 ? "meteor" : "previous-spell recast excluded") >= 0;
				print("[impactadditional] " + ids[i] + " rank=" + rank + " expected=" + expected + " valid=" + valid);
				ok = ok && valid;
			}
			ok = ok && counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash))
				&& level == record.GetSkillLevel(def) && live is player.GetSkill(def.m_idHash);
		}
		auto meteor = GameLabImpactFamilyChecks::Find("wiz_meteor");
		if (meteor is null || meteor.m_levelParams.isEmpty() || meteor.m_type != PlayerSkillType::Spell)
		{
			print("[impactadditional] synthetic burning component contract missing meteor definition");
			ok = false;
		}
		else
		{
			SValueBuilder burning;
			burning.PushDictionary();
			burning.PushString("class", "SpawnUnit");
			burning.PushString("unit", "players/wizard/units/meteor_burning.unit");
			burning.PopDictionary();
			HWP::ImpactTips::HitDamagePreview preview(player, PlayerSkillType::Spell, meteor.m_idHash, 1.0f);
			array<SValue@> before = player.m_currSkillData;
			array<SValue@> context;
			auto binds = meteor.m_levelParams[0] is null ? null : meteor.m_levelParams[0].GetDictionaryEntry("binds");
			if (binds !is null && binds.GetType() == SValueType::Dictionary) context.insertLast(binds);
			player.m_currSkillData = context;
			auto boundDamage = player.FetchData("meteor-dmg");
			bool bindValid = context.length() == 1 && boundDamage !is null && boundDamage.GetInteger() == 100;
			if (!bindValid) print("[impactadditional] synthetic burning component invalid meteor-dmg bind context");
			bool handled = bindValid && HWP::ImpactTips::ReadKnownSpawn(preview, burning.Build(), 0);
			player.m_currSkillData = before;
			int64 expected = Expected(player, 100, 100, 0, 1.0f);
			bool valid = bindValid && handled && expected > 0 && preview.damage.length() == 1
				&& Has(preview, expected, "hit_explosion") && preview.partial
				&& preview.reason.findFirst("additional spawned burning area damage excluded") >= 0;
			print("[impactadditional] synthetic burning component contract expected=" + expected + " packets=" + preview.damage.length() + " reason=" + preview.reason + " valid=" + valid);
			ok = ok && valid;
			SValueBuilder comet;
			comet.PushDictionary();
			comet.PushString("class", "SpawnUnit");
			comet.PushString("unit", "players/wizard/units/comet.unit");
			comet.PopDictionary();
			HWP::ImpactTips::HitDamagePreview unknown(player, PlayerSkillType::Spell, meteor.m_idHash, 1.0f);
			bool unknownHandled = HWP::ImpactTips::ReadKnownSpawn(unknown, comet.Build(), 0);
			bool unknownValid = !unknownHandled && unknown.damage.isEmpty();
			print("[impactadditional] synthetic unknown comet handled=" + unknownHandled + " packets=" + unknown.damage.length());
			ok = ok && unknownValid;
		}
		auto leap = GameLabImpactFamilyChecks::Find("hwp_thief_shadow_strike");
		if (leap is null || leap.m_levelParams.length() < 5 || leap.m_type != PlayerSkillType::Spell)
		{
			print("[impactadditional] shadow strike missing definition, ranks, or spell type");
			ok = false;
		}
		else
		{
			int level = record.GetSkillLevel(leap);
			auto live = player.GetSkill(leap.m_idHash);
			int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + leap.m_idHash));
			array<int> bases = {60, 80, 100, 120, 150};
			for (int rank = 1; rank <= 5; rank++)
			{
				int64 expected = Expected(player, bases[rank - 1], 0, 0, Multiplier(player, leap, rank));
				auto preview = HWP::ImpactTips::DefinitionPreview(leap, rank, record);
				bool valid = expected > 0 && Has(preview, expected, "hit_explosion")
					&& preview.partial && preview.classification == "damage"
					&& (preview.reason.findFirst("leap") >= 0 || preview.reason.findFirst("landing") >= 0)
					&& preview.sourceId == leap.m_idHash && preview.sourceType == leap.m_type;
				print("[impactadditional] shadow strike rank=" + rank + " expected=" + expected + " valid=" + valid);
				if (!valid && preview !is null)
				{
					print("[impactadditional] shadow strike classification=" + preview.classification + " reason=" + preview.reason + " sourceId=" + preview.sourceId + " sourceType=" + int(preview.sourceType));
					for (uint p = 0; p < preview.damage.length(); p++)
						print("[impactadditional] shadow strike packet=" + preview.damage[p] + " label=" + (p < preview.labels.length() ? preview.labels[p] : "<missing>"));
				}
				else if (!valid) print("[impactadditional] shadow strike preview absent");
				ok = ok && valid;
			}
			ok = ok && level == record.GetSkillLevel(leap) && live is player.GetSkill(leap.m_idHash)
				&& counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + leap.m_idHash));
		}
		auto recoil = GameLabImpactFamilyChecks::Find("hwp_fs_snipe_recoil");
		auto parent = GameLabImpactFamilyChecks::Find("hwp_fs_snipe");
		if (recoil is null || parent is null || recoil.m_parentSkill !is parent || recoil.m_levelParams.isEmpty())
		{
			print("[impactadditional] recoil projection missing definition or parent link");
			ok = false;
		}
		else
		{
			int parentRank = record.GetSkillLevel(parent);
			int64 parentCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + parent.m_idHash));
			if (parentRank < 1 || parentRank > 2)
			{
				print("[impactadditional] recoil projection unsupported parent rank=" + parentRank);
				ok = false;
			}
			else
			{
				int64 expected = GameLabImpactFamilyChecks::Expected(player, "hwp_fs_snipe", parentRank);
				auto preview = HWP::ImpactTips::DefinitionPreview(recoil, 1, record);
				bool valid = preview !is null && expected > 0 && Has(preview, expected, "hit_projectile")
					&& preview.sourceId == parent.m_idHash && preview.sourceType == parent.m_type
					&& preview.sourceMultiplier == 1.0f && preview.partial
					&& preview.reason.findFirst("Parent skill projection") >= 0
					&& preview.reason.findFirst("no standalone cast") >= 0;
				if (preview !is null)
					print("[impactadditional] recoil parentRank=" + parentRank + " expected=" + expected + " sourceId=" + preview.sourceId + " parentId=" + parent.m_idHash + " reason=" + preview.reason + " valid=" + valid);
				else print("[impactadditional] recoil preview absent expected=" + expected);
				ok = ok && valid;
			}
			ok = ok && parentRank == record.GetSkillLevel(parent)
				&& parentCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + parent.m_idHash));
		}
		for (int rank = 1; rank <= 3; rank++)
		{
			string path = "players/sorcerer/buffs_sorcerer.sval:flamewalker_damage_" + rank;
			SValueBuilder b;
			b.PushDictionary();
			b.PushString("class", "ApplyBuff");
			b.PushString("buff", path);
			b.PopDictionary();
			HWP::ImpactTips::HitDamagePreview preview(player, PlayerSkillType::Spell, 0, 1.0f);
			bool handled = HWP::ImpactTips::ReadBuffDamage(preview, b.Build(), "hit_direct", 0);
			int64 expected = Expected(player, 0, 15 * rank, 0, 1.0f);
			bool valid = handled && expected > 0 && Has(preview, expected, "hit_tick") && preview.partial
				&& preview.reason.findFirst("fresh buff full-intensity single tick") >= 0;
			print("[impactadditional] synthetic buff " + path + " expected=" + expected + " valid=" + valid);
			ok = ok && valid;
		}
		for (int i = 0; i < 3; i++)
		{
			SValueBuilder b;
			b.PushDictionary();
			b.PushString("class", i == 2 ? "AddStacks" : "ApplyBuff");
			b.PushString("buff", "players/sorcerer/buffs_sorcerer.sval:flamewalker_damage_1");
			if (i == 0) b.PushBoolean("target-self", true);
			if (i == 1) b.PushInteger("duration", 0);
			b.PopDictionary();
			HWP::ImpactTips::HitDamagePreview rejected(player, PlayerSkillType::Spell, 0, 1.0f);
			bool handled = HWP::ImpactTips::ReadBuffDamage(rejected, b.Build(), "hit_direct", 0);
			string reason = i == 0 ? "self-target" : "duration is not positive";
			bool valid = rejected.damage.isEmpty() && (i == 2 ? !handled
				: handled && rejected.partial && rejected.reason.findFirst(reason) >= 0);
			print("[impactadditional] rejection=" + i + " handled=" + handled + " packets=" + rejected.damage.length() + " reason=" + rejected.reason + " valid=" + valid);
			ok = ok && valid;
		}
		SValueBuilder packetData;
		packetData.PushDictionary();
		packetData.PushString("class", "Damage");
		packetData.PushInteger("physical", 1);
		packetData.PushInteger("pure", 1);
		packetData.PopDictionary();
		auto data = packetData.Build();
		Damage effect(player.m_unit, data);
		HWP::ImpactTips::HitDamagePreview packet(player, PlayerSkillType::Spell, 0, 1.0f);
		packet.Packet(effect, "hit_direct", 0.5f);
		int roundedBase = damage_round(0.5f);
		int64 packetExpected = Expected(player, roundedBase, 0, roundedBase, 1.0f);
		bool packetValid = packetExpected > 0 && packet.damage.length() == 1 && Has(packet, packetExpected, "hit_direct");
		print("[impactadditional] fractional packet expected=" + packetExpected + " actual=" + (packet.damage.isEmpty() ? int64(0) : packet.damage[0]) + " reason=" + packet.reason + " valid=" + packetValid);
		ok = ok && packetValid;
		HWP::ImpactTips::HitDamagePreview invalidIntensity(player, PlayerSkillType::Spell, 0, 1.0f);
		invalidIntensity.Packet(effect, "hit_direct", 1.1f);
		bool intensityValid = invalidIntensity.damage.isEmpty() && invalidIntensity.partial
			&& invalidIntensity.reason.findFirst("intensity outside supported range") >= 0;
		print("[impactadditional] invalid intensity packets=" + invalidIntensity.damage.length() + " reason=" + invalidIntensity.reason + " valid=" + intensityValid);
		ok = ok && intensityValid;
		ok = ok && record.actor is player && fetch.length() == player.m_currSkillData.length()
			&& equipment.length() == record.equipped.m_items.length() && skills.length() == player.m_skills.length();
		for (uint i = 0; i < fetch.length() && i < player.m_currSkillData.length(); i++) ok = ok && fetch[i] is player.m_currSkillData[i];
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++) ok = ok && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < skills.length() && i < player.m_skills.length(); i++)
			ok = ok && skills[i] is player.m_skills[i] && counters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId));
		HWP::Commands::Reply(ok ? "impactadditional PASS: definition and synthetic buff reader checks" : "impactadditional FAIL: see log");
	}

	void Init()
	{
		HWP::Commands::Register("impactadditional", ": check additional definition and buff readers", HWP::Commands::Handler(GameLabImpactAdditionalChecks::Check));
	}
}
