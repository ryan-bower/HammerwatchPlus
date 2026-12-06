namespace GameLabImpactTips
{
	HWPImpactInspector@ inspector;

	int64 SorcererDamage(PlayerBase@ player, Skills::Skill@ skill, int rank)
	{
		auto stats = player.m_record.currStats;
		float mul = player.m_buffs.DamageMul() * stats.DamageMul * skill.m_modDamageMul
			* (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
		if (skill.m_id == "elemental_orb")
		{
			int base = rank == 1 ? 10 : 12;
			return int64(damage_round(base * mul * stats.FireDamageMul))
				+ damage_round(base * mul * stats.IceDamageMul)
				+ damage_round(base * mul * stats.LightningDamageMul);
		}
		return damage_round((rank == 1 ? 50 : 70) * mul * stats.IceDamageMul);
	}

	string SorcererLabel(const string &in id, int64 damage)
	{
		string key = id == "elemental_orb" ? "hit_explosion" : "hit_projectile";
		return Resources::GetString(".hwp.impacttips." + key, {{"damage", formatThousands(damage, true)}});
	}

	Skills::Skill@ SorcererSkill(PlayerBase@ player, const string &in id)
	{
		for (uint i = 0; i < player.m_skills.length(); i++)
			if (player.m_skills[i].m_id == id)
				return player.m_skills[i];
		return null;
	}

	void SorcererCheck(array<string>@ args)
	{
		if (args.length() < 2 || (args[0] != "elemental_orb" && args[0] != "ice_frost_nova"))
		{
			HWP::Commands::Reply("impactsorcerer FAIL: skill and rank required");
			return;
		}
		auto record = GetLocalPlayerRecord();
		auto player = cast<PlayerBase>(record.actor);
		auto skill = SorcererSkill(player, args[0]);
		if (skill is null || (args[1] != "1" && args[1] != "2"))
		{
			HWP::Commands::Reply("impactsorcerer FAIL: missing skill or unsupported rank");
			return;
		}
		array<SValue@> before = player.m_currSkillData;
		int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		int64 expected = SorcererDamage(player, skill, parseInt(args[1]));
		HWP::ImpactTips::HitDamagePreview preview(player, skill);
		preview.Read();
		string label = SorcererLabel(args[0], expected);
		bool found = false;
		for (uint i = 0; i < preview.damage.length(); i++)
			if (preview.damage[i] == expected && preview.labels[i] == (args[0] == "elemental_orb" ? "hit_explosion" : "hit_projectile"))
				found = true;
		string text = HWP::ImpactTips::SkillText(skill, record);
		bool unchanged = before.length() == player.m_currSkillData.length();
		for (uint i = 0; unchanged && i < before.length(); i++)
			unchanged = before[i] is player.m_currSkillData[i];
		unchanged = unchanged && counter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		if (!found || !unchanged || text.findFirst(label) < 0)
			HWP::Commands::Reply("impactsorcerer FAIL: " + args[0] + " preview=" + found + " unchanged=" + unchanged + " label=" + label);
		else
			HWP::Commands::Reply("impactsorcerer PASS: " + args[0] + " " + label + " fetch/counter unchanged");
	}

	void OpenSorcererInspector(array<string>@ args)
	{
		if (args.isEmpty()) return;
		auto gm = cast<BaseGameMode>(g_gameMode);
		@inspector = HWPImpactInspector(gm.m_guiBuilder);
		inspector.Collect();
		for (uint i = 0; i < inspector.m_skills.length(); i++)
			if (inspector.m_skills[i].m_id == args[0])
			{
				inspector.m_entry = int(i);
				inspector.Refresh();
				gm.m_windowManager.AddWindowObject(inspector);
				return;
			}
		HWP::Commands::Reply("impactinspect FAIL: skill absent");
	}

	void CheckSorcererInspector(array<string>@ args)
	{
		if (args.length() < 2 || inspector is null || inspector.m_entry < 0 || inspector.m_entry >= int(inspector.m_skills.length()))
		{
			HWP::Commands::Reply("impactinspect FAIL: inspector absent");
			return;
		}
		auto skill = inspector.m_skills[inspector.m_entry];
		auto player = cast<PlayerBase>(GetLocalPlayerRecord().actor);
		string title = args[0] == "elemental_orb" ? "Elemental Orb" : "Frost Nova";
		string label = SorcererLabel(args[0], SorcererDamage(player, skill, parseInt(args[1])));
		string text = inspector.m_body.m_str;
		if (skill.m_id == args[0] && text.findFirst(title + "\n") == 0 && text.findFirst(label) >= 0)
			HWP::Commands::Reply("impactinspect PASS: " + title + " " + label);
		else
			HWP::Commands::Reply("impactinspect FAIL: expected " + title + " " + label);
	}

	void CheckRawSafety(array<string>@ args)
	{
		auto player = cast<PlayerBase>(GetLocalPlayerRecord().actor);
		auto skill = SorcererSkill(player, "elemental_orb");
		if (skill is null)
		{
			HWP::Commands::Reply("impactraw FAIL: orb absent");
			return;
		}
		array<string> extra = {"", "condition", "intensity", "weapon"};
		bool ok = true;
		for (uint i = 0; i < extra.length(); i++)
		{
			SValueBuilder b;
			b.PushDictionary();
			b.PushArray("effects");
			b.PushDictionary();
			b.PushFloat("enemy-dmg", 1.0f);
			if (!extra[i].isEmpty()) b.PushFloat(extra[i], 1.0f);
			b.PopDictionary();
			b.PushDictionary();
			b.PushString("class", "Damage");
			b.PushInteger("fire", 10);
			b.PopDictionary();
			b.PopArray();
			b.PopDictionary();
			HWP::ImpactTips::HitDamagePreview preview(player, skill);
			preview.RawEffects(b.Build(), "", "hit_projectile", 0);
			ok = ok && (i == 0 ? (!preview.partial && preview.damage.length() == 1)
				: (preview.partial && preview.damage.isEmpty()));
		}
		HWP::Commands::Reply(ok ? "impactraw PASS: neutral accepted, extra keys rejected" : "impactraw FAIL: unsafe classless modifier");
	}

	string TooltipText(ToolTip@ tip)
	{
		string text;
		if (tip is null || tip.m_blocks is null) return text;
		for (uint i = 0; i < tip.m_blocks.m_blocks.length(); i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(tip.m_blocks.m_blocks[i]);
			if (block !is null) text += block.m_sText;
		}
		return text;
	}

	bool TooltipHasLine(ToolTip@ tip, const string &in expected)
	{
		if (tip is null || tip.m_blocks is null) return false;
		for (uint i = 0; i < tip.m_blocks.m_blocks.length(); i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(tip.m_blocks.m_blocks[i]);
			if (block is null) continue;
			auto lines = block.m_sText.split("\n");
			for (uint j = 0; j < lines.length(); j++)
				if (lines[j] == expected) return true;
		}
		return false;
	}

	string TooltipLastText(ToolTip@ tip)
	{
		if (tip is null || tip.m_blocks is null || tip.m_blocks.m_blocks.isEmpty()) return "<no blocks>";
		auto block = cast<ScalableBlocks::TextBlock>(tip.m_blocks.m_blocks[tip.m_blocks.m_blocks.length() - 1]);
		return block is null ? "<non-text block>" : block.m_sText.substr(0, 500);
	}

	WindowSkillTrainer@ trainerWindow;
	PlayerBase@ trainerPlayer;
	array<SValue@> trainerFetch;
	int64 trainerCounter;
	string trainerOriginal;
	uint trainerOriginalBlocks;
	PickSkillWidget@ trainerTarget;
	int trainerObserveMs;
	int trainerCaptureMs;
	int trainerHoldMs;
	uint trainerGeneration;
	bool trainerPassed;
	bool trainerDrift;
	string trainerId, trainerState, trainerExpected;
	int trainerRank, trainerPlayerRank;
	PlayerSkillDef@ trainerDef;
	array<string> trainerBaseline;
	array<Equipment::Equipment@> trainerEquipment;
	array<Skills::Skill@> trainerSkills;
	array<int64> trainerCounters;
	array<string> trainerPickedKeys, trainerComboKeys, trainerTempKeys;
	array<int> trainerPicked, trainerCombos, trainerTemps;
	float trainerHp, trainerMana;
	int trainerAttackPower, trainerSpellPower;

	bool TrainerState(PlayerRecord@ record, PlayerBase@ player)
	{
		if (record is null || player is null || player !is trainerPlayer || trainerDef is null
			|| record.equipped is null || record.hp != trainerHp || record.mana != trainerMana
			|| record.currStats.AttackPower != trainerAttackPower || record.currStats.SpellPower != trainerSpellPower
			|| record.GetSkillLevel(trainerDef) != trainerPlayerRank
			|| trainerFetch.length() != player.m_currSkillData.length()
			|| trainerEquipment.length() != record.equipped.m_items.length()
			|| trainerSkills.length() != player.m_skills.length()
			|| !GameLabImpactSkillSweep::SameSkills(record.pickedSkills, trainerPickedKeys, trainerPicked)
			|| !GameLabImpactSkillSweep::SameSkills(record.pickedComboSkills, trainerComboKeys, trainerCombos)
			|| !GameLabImpactSkillSweep::SameSkills(record.pickedTempSkills, trainerTempKeys, trainerTemps)) return false;
		for (uint i = 0; i < trainerFetch.length(); i++) if (trainerFetch[i] !is player.m_currSkillData[i]) return false;
		for (uint i = 0; i < trainerEquipment.length(); i++) if (trainerEquipment[i] !is record.equipped.m_items[i]) return false;
		for (uint i = 0; i < trainerSkills.length(); i++)
			if (trainerSkills[i] !is player.m_skills[i] || trainerCounters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + trainerSkills[i].m_skillId))) return false;
		return trainerCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + trainerDef.m_idHash));
	}

	bool TrainerTooltip(ToolTip@ tip)
	{
		if (!GameLabImpactSkillSweep::Prefix(tip, trainerBaseline, trainerOriginalBlocks)) return false;
		string text = TooltipText(tip);
		return !trainerOriginal.isEmpty() && text.findFirst(trainerOriginal) == 0
			&& !trainerExpected.isEmpty() && text.findFirst(trainerExpected) >= 0;
	}

	void CheckTrainer(array<string>@ args)
	{
		if (!args.isEmpty() && args[0] == "capturecheck")
		{
			if (!trainerPassed || trainerDrift || trainerHoldMs <= 0)
				HWP::Commands::Reply("impacttrainer capturecheck FAIL: capture hold absent or drifted");
			else
			{
				trainerCaptureMs = 500;
				HWP::Commands::Reply("impacttrainer capturecheck READY");
			}
			return;
		}
		auto record = GetLocalPlayerRecord();
		auto player = record is null ? null : cast<PlayerBase>(record.actor);
		auto gm = cast<BaseGameMode>(g_gameMode);
		auto window = gm is null || gm.m_windowManager is null ? null : cast<WindowSkillTrainer>(gm.m_windowManager.GetCurrentWindow());
		bool prepare = !args.isEmpty() && args[0] == "prepare";
		if (prepare)
		{
			trainerGeneration++;
			trainerPassed = false; trainerDrift = false;
			trainerHoldMs = 0; trainerCaptureMs = 0; trainerObserveMs = 0;
			@trainerTarget = null; @trainerWindow = null;
		}
		string id = prepare ? "fireball" : trainerId;
		int rank = prepare ? 2 : trainerRank;
		string expectedState = prepare ? "buyable" : trainerState;
		if (prepare && args.length() != 1)
		{
			if (args.length() != 4 || args[1].isEmpty() || args[1].length() > 128
				|| (args[3] != "owned" && args[3] != "buyable" && args[3] != "unavailable"))
			{
				HWP::Commands::Reply("impacttrainer FAIL: expected prepare skill rank owned|buyable|unavailable");
				return;
			}
			id = args[1]; rank = parseInt(args[2]); expectedState = args[3];
			if (rank < 1 || rank > 64 || args[2] != "" + rank)
			{
				HWP::Commands::Reply("impacttrainer FAIL: invalid rank");
				return;
			}
		}
		auto def = player is null || record.playerClass is null ? null : record.playerClass.GetSkillDef(HashString(id));
		if (window is null || def is null || HWP::SkillInsights::g_provider is null || !HWP::SkillInsights::g_provider.Enabled())
		{
			HWP::Commands::Reply("impacttrainer FAIL: trainer, provider or definition absent");
			return;
		}
		if (rank < 1 || rank > 64 || rank > int(def.m_levelParams.length()))
		{
			HWP::Commands::Reply("impacttrainer FAIL: rank outside authored levels");
			return;
		}
		PickSkillWidget@ target;
		uint matches = 0;
		uint examined = 0;
		for (uint i = 0; i < window.m_skillWidgets.length(); i++)
			for (uint j = 0; j < window.m_skillWidgets[i].length(); j++)
			{
				if (++examined > 256)
				{
					HWP::Commands::Reply("impacttrainer FAIL: row enumeration limit");
					return;
				}
				auto widget = window.m_skillWidgets[i][j];
				Skills::Skill@ widgetSkill = widget.m_skill;
				if (widgetSkill is null) @widgetSkill = widget.m_plrSkill;
				if (widgetSkill !is null && widgetSkill.m_id == id && widget.m_lvl == rank - 1)
				{
					@target = widget;
					matches++;
				}
			}
		if (matches != 1 || target is null || target.m_shopItem is null || target.m_plrSkillDef !is null || !target.m_visible || !target.m_enabled
			|| (expectedState == "owned" && !target.m_owned)
			|| (expectedState == "buyable" && (target.m_owned || !target.m_buyable))
			|| (expectedState == "unavailable" && (target.m_owned || target.m_buyable)))
		{
			HWP::Commands::Reply("impacttrainer FAIL: target not unique, visible, or in expected state " + id + " " + rank + " " + expectedState);
			return;
		}
		vec4 bounds = target.GetRect();
		vec4 clip = window.m_scrollbar is null ? vec4(0) : vec4(window.m_scrollbar.m_origin.x, window.m_scrollbar.m_origin.y,
			window.m_scrollbar.m_width, window.m_scrollbar.m_height + 1);
		if (window.m_scrollbar is null || bounds.z <= 0 || bounds.w <= 0 || bounds.x < clip.x || bounds.y < clip.y
			|| bounds.x + bounds.z > clip.x + clip.z || bounds.y + bounds.w > clip.y + clip.w)
		{
			HWP::Commands::Reply("impacttrainer FAIL: target clipped " + id + " " + rank);
			return;
		}
		vec2 center = (window.m_origin + vec2(bounds.x + bounds.z * 0.5f, bounds.y + bounds.w * 0.5f)) * gm.m_wndScale;
		vec2 pixel = vec2(int(center.x), int(center.y)) / gm.m_wndScale - window.m_origin;
		if (pixel.x < bounds.x || pixel.y < bounds.y || pixel.x >= bounds.x + bounds.z || pixel.y >= bounds.y + bounds.w)
		{
			HWP::Commands::Reply("impacttrainer FAIL: quantized target center outside row");
			return;
		}
		if (prepare)
		{
			trainerId = id; trainerRank = rank; trainerState = expectedState;
			@trainerDef = def; @trainerPlayer = player;
			trainerPlayerRank = record.GetSkillLevel(def);
			trainerFetch = player.m_currSkillData;
			trainerEquipment = record.equipped.m_items;
			trainerSkills = player.m_skills;
			trainerPickedKeys = record.pickedSkills.getKeys();
			trainerComboKeys = record.pickedComboSkills.getKeys();
			trainerTempKeys = record.pickedTempSkills.getKeys();
			trainerPicked = GameLabImpactSkillSweep::SkillValues(record.pickedSkills, trainerPickedKeys);
			trainerCombos = GameLabImpactSkillSweep::SkillValues(record.pickedComboSkills, trainerComboKeys);
			trainerTemps = GameLabImpactSkillSweep::SkillValues(record.pickedTempSkills, trainerTempKeys);
			trainerCounters.resize(0);
			for (uint i = 0; i < trainerSkills.length(); i++) trainerCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + trainerSkills[i].m_skillId)));
			trainerCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
			trainerHp = record.hp; trainerMana = record.mana;
			trainerAttackPower = record.currStats.AttackPower; trainerSpellPower = record.currStats.SpellPower;
			HWP::SkillInsights::Provider@ provider = HWP::SkillInsights::g_provider;
			ITooltip@ latest = HWP::ItemInsights::g_latest;
			HWP::SkillInsights::Set(null);
			Skills::Skill@ targetSkill = target.m_skill;
			if (targetSkill is null) @targetSkill = target.m_plrSkill;
			auto original = CreateSkillTooltip(null, targetSkill, target.m_lvl, target.m_owned, target.m_buyable);
			HWP::SkillInsights::Set(provider);
			@HWP::ItemInsights::g_latest = latest;
			bool nativeFetchUnchanged = trainerFetch.length() == player.m_currSkillData.length();
			for (uint i = 0; nativeFetchUnchanged && i < trainerFetch.length(); i++)
				if (trainerFetch[i] !is player.m_currSkillData[i]) nativeFetchUnchanged = false;
			print("[impacttrainer:prepare] native_fetch_unchanged=" + nativeFetchUnchanged);
			if (!nativeFetchUnchanged)
			{
				player.m_currSkillData = trainerFetch;
				if (original !is null) original.Cleanup();
				HWP::Commands::Reply("impacttrainer FAIL: native baseline changed fetch context");
				return;
			}
			if (original is null || original.m_blocks is null)
			{
				HWP::Commands::Reply("impacttrainer FAIL: native baseline absent");
				return;
			}
			trainerOriginal = TooltipText(original);
			trainerOriginalBlocks = original.m_blocks.m_blocks.length();
			trainerBaseline.resize(0);
			for (uint i = 0; i < trainerOriginalBlocks; i++)
			{
				auto block = cast<ScalableBlocks::TextBlock>(original.m_blocks.m_blocks[i]);
				trainerBaseline.insertLast(block is null ? "<nontext>" : block.m_sText);
			}
			original.Cleanup();
			trainerExpected = provider.Describe(def, rank, record);
			bool providerFetchUnchanged = trainerFetch.length() == player.m_currSkillData.length();
			for (uint i = 0; providerFetchUnchanged && i < trainerFetch.length(); i++)
				if (trainerFetch[i] !is player.m_currSkillData[i]) providerFetchUnchanged = false;
			print("[impacttrainer:prepare] provider_fetch_unchanged=" + providerFetchUnchanged);
			if (!TrainerState(record, player) || trainerExpected.isEmpty())
			{
				player.m_currSkillData = trainerFetch;
				HWP::Commands::Reply("impacttrainer FAIL: provider text absent or preview state changed");
				return;
			}
			@trainerWindow = window;
			@trainerTarget = target;
			trainerObserveMs = 5000;
			HWP::Commands::Reply("impacttrainer READY: " + id + " rank=" + rank + " state=" + expectedState);
			return;
		}
		auto tip = cast<ToolTip>(gm.m_windowManager.m_tooltip);
		bool oracle = true;
		if (id == "fireball" && rank == 2)
		{
			auto skill = SorcererSkill(player, "fireball");
			if (skill is null) oracle = false;
			else
			{
				float mul = player.m_buffs.DamageMul() * record.currStats.DamageMul * skill.m_modDamageMul
					* (Tweak::DamagePowerDivisor + record.currStats.SpellPower) / Tweak::DamagePowerDivisor;
				oracle = TooltipHasLine(tip, SorcererLabel("fireball", damage_round(90 * mul * record.currStats.FireDamageMul)));
			}
		}
		bool unchanged = TrainerState(record, player);
		bool timedOut = !args.isEmpty() && args[0] == "timeout";
		bool capture = !args.isEmpty() && args[0] == "capture";
		bool ok = !timedOut && (!capture || (trainerPassed && !trainerDrift && trainerHoldMs > 0))
			&& trainerWindow is window && trainerTarget is target && target.m_hovering && tip !is null
			&& window.m_scrollbar !is null && window.m_scrollbar.m_input.GetCurrentInteractable() is target
			&& gm.m_windowManager.m_tooltip is HWP::ItemInsights::g_latest
			&& TrainerTooltip(tip) && oracle && unchanged;
		if (!ok)
		{
			if (timedOut) print("[impacttrainer:timeout] no actual target hover within 5000 ms");
			auto current = window.m_scrollbar is null ? null : window.m_scrollbar.m_input.GetCurrentInteractable();
			vec2 mouse = GetGameModeMousePosition();
			int64 counter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + def.m_idHash));
			uint blocks = tip is null || tip.m_blocks is null ? 0 : tip.m_blocks.m_blocks.length();
			print("[impacttrainer:target] hover=" + target.m_hovering + " buyable=" + target.m_buyable
				+ " owned=" + target.m_owned + " rank=" + target.m_lvl + " player_rank=" + record.GetSkillLevel(def)
				+ " window_same=" + (trainerWindow is window) + " window_type=" + Reflect::GetTypeName(window));
			print("[impacttrainer:input] mouse=" + mouse.x + "," + mouse.y + " scrollbar=" + (window.m_scrollbar !is null)
				+ " current_type=" + (current is null ? "<null>" : Reflect::GetTypeName(current))
				+ " current_id=" + (current is null ? "<null>" : current.m_id) + " current_is_target=" + (current is target));
			print("[impacttrainer:tooltip] type=" + (gm.m_windowManager.m_tooltip is null ? "<null>" : Reflect::GetTypeName(gm.m_windowManager.m_tooltip))
				+ " latest_type=" + (HWP::ItemInsights::g_latest is null ? "<null>" : Reflect::GetTypeName(HWP::ItemInsights::g_latest))
				+ " latest_same=" + (gm.m_windowManager.m_tooltip is HWP::ItemInsights::g_latest)
				+ " provider_contract=" + TrainerTooltip(tip) + " fireball_oracle=" + oracle
				+ " native_retained=" + (!trainerOriginal.isEmpty() && TooltipText(tip).findFirst(trainerOriginal) >= 0)
				+ " blocks=" + trainerOriginalBlocks + "->" + blocks + " growth=" + (blocks > trainerOriginalBlocks));
			print("[impacttrainer:last] " + TooltipLastText(tip));
			print("[impacttrainer:state] player_same=" + (trainerPlayer is player) + " fetch_lengths=" + trainerFetch.length()
				+ "->" + player.m_currSkillData.length() + " counter=" + trainerCounter + "->" + counter);
			for (uint i = 0; i < trainerFetch.length() && i < player.m_currSkillData.length() && i < 16; i++)
				print("[impacttrainer:fetch] index=" + i + " same=" + (trainerFetch[i] is player.m_currSkillData[i])
					+ " before_null=" + (trainerFetch[i] is null) + " after_null=" + (player.m_currSkillData[i] is null));
		}
		if (capture)
			HWP::Commands::Reply(ok ? "impacttrainer capturecheck PASS: " + id + " rank=" + rank + " state=" + expectedState
				: "impacttrainer capturecheck FAIL: hover, tooltip, native text or state mismatch");
		else
		{
			trainerPassed = ok;
			HWP::Commands::Reply(ok ? "impacttrainer PASS: " + id + " rank=" + rank + " state=" + expectedState
				: "impacttrainer FAIL: hover, tooltip, native text or state mismatch");
		}
	}

	void ObserveTrainer(int ms, bool paused)
	{
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (trainerHoldMs > 0)
		{
			trainerHoldMs -= ms;
			if (gm is null || gm.m_windowManager is null || gm.m_windowManager.GetCurrentWindow() !is trainerWindow || trainerTarget is null)
				trainerDrift = true;
			else if (!paused && trainerCaptureMs <= 0)
			{
				auto tip = cast<ToolTip>(gm.m_windowManager.m_tooltip);
				auto record = GetLocalPlayerRecord();
				auto player = record is null ? null : cast<PlayerBase>(record.actor);
				bool state = TrainerState(record, player);
				vec2 mouse = gm.GetMousePos() / gm.m_wndScale - trainerWindow.m_origin;
				vec4 rect = trainerTarget.GetRect();
				if (trainerWindow.m_scrollbar is null || !trainerWindow.m_scrollbar.m_hovering
					|| trainerWindow.m_scrollbar.m_input.m_hovering !is trainerTarget || !trainerTarget.m_hovering
					|| mouse.x < rect.x || mouse.y < rect.y || mouse.x >= rect.x + rect.z || mouse.y >= rect.y + rect.w
					|| tip is null || gm.m_windowManager.m_tooltip !is HWP::ItemInsights::g_latest
					|| !state || !TrainerTooltip(tip))
					trainerDrift = true;
			}
		}
		if (trainerCaptureMs > 0)
		{
			trainerCaptureMs -= ms;
			if (trainerDrift || trainerHoldMs <= 0 || trainerCaptureMs <= 0)
			{
				trainerCaptureMs = 0;
				HWP::Commands::Reply("impacttrainer capturecheck FAIL: hold expired, window changed or hover not restored");
			}
		}
		if (trainerObserveMs <= 0 && trainerCaptureMs <= 0) return;
		if (trainerObserveMs > 0) trainerObserveMs -= ms;
		if (gm !is null && gm.m_windowManager !is null && trainerWindow !is null
			&& gm.m_windowManager.GetCurrentWindow() is trainerWindow && trainerTarget !is null
			&& trainerWindow.m_scrollbar !is null && trainerWindow.m_scrollbar.m_hovering
			&& trainerWindow.m_scrollbar.m_input.m_hovering is trainerTarget && trainerTarget.m_hovering)
		{
			vec2 mouse = gm.GetMousePos() / gm.m_wndScale - trainerWindow.m_origin;
			vec4 rect = trainerTarget.GetRect();
			if (mouse.x >= rect.x && mouse.y >= rect.y && mouse.x < rect.x + rect.z && mouse.y < rect.y + rect.w)
			{
				if (trainerCaptureMs > 0)
				{
					trainerCaptureMs = 0;
					array<string> args = {"capture"};
					CheckTrainer(args);
				}
				else
				{
					trainerObserveMs = 0;
					array<string> args;
					CheckTrainer(args);
					if (trainerPassed)
					{
						vec2 desired = (trainerWindow.m_origin + vec2(rect.x + rect.z * 0.5f, rect.y + rect.w * 0.5f)) * gm.m_wndScale;
						vec2 point = vec2(int(desired.x), int(desired.y));
						vec2 actual = gm.GetMousePos();
						Skills::Skill@ targetSkill = trainerTarget.m_skill;
						if (targetSkill is null) @targetSkill = trainerTarget.m_plrSkill;
						auto tip = cast<ToolTip>(gm.m_windowManager.m_tooltip);
						print("[impacttrainer:capture-point] desired=" + point.x + "," + point.y + " actual=" + actual.x + "," + actual.y
							+ " widget=" + trainerTarget.m_id + " skill=" + (targetSkill is null ? "<null>" : targetSkill.m_id)
							+ " level=" + trainerTarget.m_lvl + " tooltip=" + TooltipText(tip).substr(0, 300));
						trainerHoldMs = 10000;
						gm.m_widgetScriptHosts.insertLast(GameLabImpactHoverHost(point, 10000, trainerWindow, trainerTarget, trainerGeneration));
					}
				}
				return;
			}
		}
		if (!trainerPassed && trainerObserveMs <= 0)
		{
			array<string> args = {"timeout"};
			CheckTrainer(args);
		}
	}

	void CheckNativeRanks(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		auto player = record is null ? null : cast<PlayerBase>(record.actor);
		if (player is null || record.playerClass is null || HWP::SkillInsights::g_provider is null)
		{
			HWP::Commands::Reply("impactranks FAIL: player or provider absent");
			return;
		}
		auto skill = SorcererSkill(player, "fireball");
		auto def = skill is null ? null : record.playerClass.GetSkillDef(skill.m_skillId);
		if (skill is null || def is null || record.GetSkillLevel(def) != 1)
		{
			HWP::Commands::Reply("impactranks FAIL: rank-one Fireball required");
			return;
		}
		auto params = Resources::GetSValue("gui/variable/itemtooltip_common.sval");
		HWP::SkillInsights::Provider@ provider = HWP::SkillInsights::g_provider;
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		array<SValue@> before = player.m_currSkillData;
		HWP::SkillInsights::Set(null);
		auto originalLive = CreateSkillTooltip(params, skill);
		auto original = CreateSkillTooltip(params, skill, 1, true, false);
		auto originalDefinition = CreateSkillTooltip(record, def, false);
		string originalText = TooltipText(original);
		uint originalBlocks = original.m_blocks.m_blocks.length();
		array<SValue@> nativeFetch = player.m_currSkillData;
		int64 nativeCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		player.m_currSkillData = before;
		HWP::SkillInsights::Set(provider);
		auto live = CreateSkillTooltip(params, skill);
		auto next = CreateSkillTooltip(params, skill, 1, true, false);
		auto definition = CreateSkillTooltip(record, def, false);
		bool unchanged = nativeFetch.length() == player.m_currSkillData.length();
		for (uint i = 0; unchanged && i < nativeFetch.length(); i++) unchanged = nativeFetch[i] is player.m_currSkillData[i];
		bool nativeCounterUnchanged = nativeCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		bool nativeFetchUnchanged = unchanged;
		unchanged = unchanged && nativeCounterUnchanged;
		array<SValue@> afterConstructors = player.m_currSkillData;
		player.PrepareSkillFetchData(skill.m_skillId);
		array<SValue@> previewFetch = player.m_currSkillData;
		int64 previewCounter = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		auto preview = HWP::ImpactTips::DefinitionPreview(def, 1, record);
		bool previewUnchanged = previewFetch.length() == player.m_currSkillData.length();
		for (uint i = 0; previewUnchanged && i < previewFetch.length(); i++) previewUnchanged = previewFetch[i] is player.m_currSkillData[i];
		bool previewCounterUnchanged = previewCounter == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
		bool previewFetchUnchanged = previewUnchanged;
		previewUnchanged = previewUnchanged && previewCounterUnchanged;
		player.m_currSkillData = afterConstructors;
		float mul = player.m_buffs.DamageMul() * record.currStats.DamageMul * skill.m_modDamageMul
			* (Tweak::DamagePowerDivisor + record.currStats.SpellPower) / Tweak::DamagePowerDivisor;
		string rank1 = SorcererLabel("fireball", damage_round(80 * mul * record.currStats.FireDamageMul));
		string rank2 = SorcererLabel("fireball", damage_round(90 * mul * record.currStats.FireDamageMul));
		string nextText = TooltipText(next);
		bool ok = rank1 != rank2 && TooltipHasLine(live, rank1) && TooltipHasLine(next, rank2)
			&& TooltipHasLine(definition, rank1) && nextText.findFirst(originalText) >= 0
			&& next.m_blocks.m_blocks.length() > originalBlocks && unchanged && previewUnchanged;
		if (!ok)
		{
			print("[impactranks:checks] live_rank1=" + TooltipHasLine(live, rank1)
				+ " next_rank2=" + TooltipHasLine(next, rank2) + " definition_rank1=" + TooltipHasLine(definition, rank1)
				+ " native_retained=" + (nextText.findFirst(originalText) >= 0)
				+ " block_growth=" + (next.m_blocks.m_blocks.length() > originalBlocks) + " native_expected=" + unchanged
				+ " direct_preview_unchanged=" + previewUnchanged
				+ " ranks_differ=" + (rank1 != rank2));
			print("[impactranks:expected] rank1=" + rank1 + " rank2=" + rank2);
			print("[impactranks:native-state] fetch=" + nativeFetchUnchanged + " counter=" + nativeCounterUnchanged);
			print("[impactranks:preview-state] fetch=" + previewFetchUnchanged + " counter=" + previewCounterUnchanged);
			print("[impactranks:sizes] next=" + next.m_width + "x" + next.m_height
				+ " live=" + live.m_width + "x" + live.m_height + " definition=" + definition.m_width + "x" + definition.m_height);
			print("[impactranks:next] " + TooltipLastText(next));
			print("[impactranks:live] " + TooltipLastText(live));
			print("[impactranks:definition] " + TooltipLastText(definition));
		}
		originalLive.Cleanup(); original.Cleanup(); originalDefinition.Cleanup();
		live.Cleanup(); next.Cleanup(); definition.Cleanup();
		HWP::SkillInsights::Set(provider);
		@HWP::ItemInsights::g_latest = latest;
		HWP::Commands::Reply(ok ? "impactranks PASS: native owned, target rank and definition; original retained"
			: "impactranks FAIL: native rank text, original blocks or state mismatch");
	}

	void CheckNativeWeapon(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		if (record is null || HWP::ItemInsights::g_provider is null)
		{
			HWP::Commands::Reply("impactweapon FAIL: player or provider absent");
			return;
		}
		auto item = cast<Equipment::Item>(record.equipped.m_items[EquippedItemsSlots::MainHand]);
		if (item is null || item.baseItem is null)
		{
			HWP::Commands::Reply("impactweapon FAIL: equipped main hand absent");
			return;
		}
		string base = HWP::ImpactTips::WeaponDamageText(item, record);
		string description = HWP::ItemInsights::g_provider.Describe(item, record);
		auto params = Resources::GetSValue("gui/variable/itemtooltip_common.sval");
		HWP::ItemInsights::Provider@ provider = HWP::ItemInsights::g_provider;
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		HWP::ItemInsights::Set(null);
		auto original = CreateItemTooltip(params, item, 0, 1, true);
		string originalText = TooltipText(original);
		uint originalBlocks = original.m_blocks.m_blocks.length();
		HWP::ItemInsights::Set(provider);
		auto decorated = CreateItemTooltip(params, item, 0, 1, true);
		string text = TooltipText(decorated);
		uint decoratedBlocks = decorated.m_blocks.m_blocks.length();
		HWP::ItemInsights::Decorate(decorated, item);
		bool ok = !base.isEmpty() && description.findFirst(base) >= 0
			&& text.findFirst(base) >= 0 && text.findFirst(originalText) >= 0
			&& decoratedBlocks > originalBlocks && decorated.m_blocks.m_blocks.length() == decoratedBlocks
			&& TooltipText(decorated) == text
			&& record.equipped.m_items[EquippedItemsSlots::MainHand] is item;
		original.Cleanup(); decorated.Cleanup();
		HWP::ItemInsights::Set(provider);
		@HWP::ItemInsights::g_latest = latest;
		HWP::Commands::Reply(ok ? "impactweapon PASS: native equipped item constructor and provider; original retained"
			: "impactweapon FAIL: candidate text, original blocks or equipment mismatch");
	}
	bool ComparisonPaneMatches(ToolTip@ baseline, ToolTip@ actual, Item::Item@ item, const string &in expected)
	{
		if (baseline is null || actual is null || baseline.m_blocks is null || actual.m_blocks is null
			|| expected.isEmpty() || actual.m_insightItem !is item) return false;
		uint n = baseline.m_blocks.m_blocks.length();
		if (actual.m_blocks.m_blocks.length() != n + 1 || TooltipText(baseline).isEmpty()) return false;
		for (uint i = 0; i < n; i++)
		{
			auto before = cast<ScalableBlocks::TextBlock>(baseline.m_blocks.m_blocks[i]);
			auto after = cast<ScalableBlocks::TextBlock>(actual.m_blocks.m_blocks[i]);
			if ((before is null) != (after is null)) return false;
			if (before !is null && before.m_sText != after.m_sText) return false;
		}
		auto added = cast<ScalableBlocks::TextBlock>(actual.m_blocks.m_blocks[n]);
		if (added is null || added.m_sText != expected) return false;
		uint count = 0;
		for (uint i = 0; i < actual.m_blocks.m_blocks.length(); i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(actual.m_blocks.m_blocks[i]);
			if (block !is null && block.m_sText == expected) count++;
		}
		return count == 1;
	}

	void CheckNativeComparison(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		auto player = record is null ? null : cast<PlayerBase>(record.actor);
		HWP::ItemInsights::Provider@ provider = HWP::ItemInsights::g_provider;
		if (player is null || record.equipped is null || provider is null || !provider.Enabled())
		{
			HWP::Commands::Reply("impactcompare FAIL: player, equipment or provider absent");
			return;
		}
		Item::Item@ main = record.equipped.m_items[EquippedItemsSlots::MainHand];
		Item::Item@ off = record.equipped.m_items[EquippedItemsSlots::OffHand];
		if (main is null)
		{
			HWP::Commands::Reply("impactcompare FAIL: equipped main hand absent");
			return;
		}
		auto mainParams = Item::GetTooltipStyle(main.GetQuality());
		SValue@ offParams;
		if (off !is null) @offParams = Item::GetTooltipStyle(off.GetQuality());
		if (mainParams is null || (off !is null && offParams is null))
		{
			HWP::Commands::Reply("impactcompare FAIL: native item style absent");
			return;
		}
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<SValue@> fetch = player.m_currSkillData;
		array<int64> counters;
		for (uint i = 0; i < player.m_skills.length(); i++)
			counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)));
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		HWP::ItemInsights::Set(null);
		auto baseline = CreateCompareItemTooltip(mainParams, mainParams, offParams, main, main, off, 0, main.GetPrice(), off is null ? 0 : off.GetPrice());
		HWP::ItemInsights::Set(provider);
		string mainText = provider.Describe(main, record);
		string offText;
		if (off !is null) offText = provider.Describe(off, record);
		auto actual = CreateCompareItemTooltip(mainParams, mainParams, offParams, main, main, off, 0, main.GetPrice(), off is null ? 0 : off.GetPrice());
		bool ok = baseline !is null && actual !is null && actual.m_tooltipHover !is actual.m_tooltipMain
			&& ComparisonPaneMatches(baseline.m_tooltipHover, actual.m_tooltipHover, main, mainText)
			&& ComparisonPaneMatches(baseline.m_tooltipMain, actual.m_tooltipMain, main, mainText);
		if (off !is null) ok = ok && actual.m_tooltipOff !is actual.m_tooltipHover
			&& actual.m_tooltipOff !is actual.m_tooltipMain
			&& ComparisonPaneMatches(baseline.m_tooltipOff, actual.m_tooltipOff, off, offText);
		else ok = ok && baseline.m_tooltipOff is null && actual.m_tooltipOff is null;
		float width = actual.GetSize().x + 4;
		if (off !is null) width += 4;
		float baselineWidth = baseline.GetSize().x + 4;
		if (off !is null) baselineWidth += 4;
		bool baselineFits = baselineWidth <= float(g_gameMode.m_wndWidth) - 8
			&& baseline.GetSize().y <= float(g_gameMode.m_wndHeight) - 16;
		ok = ok && HWP::ItemInsights::ComparisonWidth(actual) == width
			&& baselineFits
			&& width <= float(g_gameMode.m_wndWidth) - 8
			&& actual.GetSize().y <= float(g_gameMode.m_wndHeight) - 16;
		string hoverText = TooltipText(actual.m_tooltipHover);
		string equippedText = TooltipText(actual.m_tooltipMain);
		string otherText = TooltipText(actual.m_tooltipOff);
		uint hoverBlocks = actual.m_tooltipHover.m_blocks.m_blocks.length();
		uint mainBlocks = actual.m_tooltipMain.m_blocks.m_blocks.length();
		uint offBlocks = off is null ? 0 : actual.m_tooltipOff.m_blocks.m_blocks.length();
		HWP::ItemInsights::Decorate(actual, main);
		HWP::ItemInsights::DecorateComparison(actual, main, main, off);
		ok = ok && TooltipText(actual.m_tooltipHover) == hoverText && TooltipText(actual.m_tooltipMain) == equippedText
			&& TooltipText(actual.m_tooltipOff) == otherText && actual.m_tooltipHover.m_blocks.m_blocks.length() == hoverBlocks
			&& actual.m_tooltipMain.m_blocks.m_blocks.length() == mainBlocks
			&& (off is null || actual.m_tooltipOff.m_blocks.m_blocks.length() == offBlocks);
		ok = ok && equipment.length() == record.equipped.m_items.length() && fetch.length() == player.m_currSkillData.length()
			&& counters.length() == player.m_skills.length();
		for (uint i = 0; i < equipment.length() && i < record.equipped.m_items.length(); i++)
			ok = ok && equipment[i] is record.equipped.m_items[i];
		for (uint i = 0; i < fetch.length() && i < player.m_currSkillData.length(); i++)
			ok = ok && fetch[i] is player.m_currSkillData[i];
		for (uint i = 0; i < counters.length() && i < player.m_skills.length(); i++)
			ok = ok && counters[i] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId));
		baseline.Cleanup(); actual.Cleanup();
		HWP::ItemInsights::Set(provider);
		@HWP::ItemInsights::g_latest = latest;
		string panes = off is null ? "2" : "3";
		HWP::Commands::Reply(ok ? "impactcompare PASS: central comparison constructor, " + panes + " panes; equipped main candidate, not menu hover or unequipped simulation"
			: "impactcompare FAIL: central comparison baseline, content, fit, idempotence or state; baselineFits=" + baselineFits + " baselineWidth=" + baselineWidth + " viewportWidth=" + g_gameMode.m_wndWidth);
	}
	SkillWidget@ FindSkill(Widget@ widget, const string &in id)
	{
		if (widget is null || !widget.m_visible)
			return null;
		auto icon = cast<SkillWidget>(widget);
		if (icon !is null && ((icon.m_plrSkill !is null && icon.m_plrSkill.m_id == id)
			|| (icon.m_skill !is null && icon.m_skill.m_id == id)))
			return icon;
		for (uint i = 0; i < widget.m_children.length(); i++)
		{
			auto found = FindSkill(widget.m_children[i], id);
			if (found !is null)
				return found;
		}
		return null;
	}

	void HoverPoint(array<string>@ args)
	{
		string id = args.isEmpty() ? "fireball" : args[0];
		auto hud = GetHUD();
		for (uint i = 0; i < hud.m_components.length(); i++)
		{
			auto component = cast<HUDPlayer>(hud.m_components[i]);
			if (component is null)
				continue;
			auto icon = FindSkill(component.m_widget, id);
			if (icon is null)
				continue;
			vec2 point = (icon.m_origin + component.m_offset + vec2(icon.m_width, icon.m_height) * 0.5f)
				* component.m_scale * g_gameMode.m_wndScale;
			auto gm = cast<BaseGameMode>(g_gameMode);
			gm.m_widgetScriptHosts.insertLast(GameLabImpactHoverHost(point));
			HWP::Commands::Reply("impacthover x=" + int(point.x) + " y=" + int(point.y));
			return;
		}
		HWP::Commands::Reply("impacthover FAIL: " + id + " icon absent");
	}

	void HoverCheck(array<string>@ args)
	{
		string id = args.isEmpty() ? "fireball" : args[0];
		auto hud = GetHUD();
		for (uint i = 0; i < hud.m_components.length(); i++)
		{
			auto component = cast<HWPImpactSkillHUD>(hud.m_components[i]);
			if (component is null || component.m_tip is null || component.m_hovered is null)
				continue;
			string rendered;
			for (uint j = 0; j < component.m_tip.m_blocks.m_blocks.length(); j++)
			{
				auto block = cast<ScalableBlocks::TextBlock>(component.m_tip.m_blocks.m_blocks[j]);
				if (block !is null)
					rendered += block.m_sText;
			}
			string label = id == "elemental_orb" ? "Explosion hit (up to):" : "Projectile hit:";
			if (args.length() >= 2 && (id == "elemental_orb" || id == "ice_frost_nova"))
				label = SorcererLabel(id, SorcererDamage(cast<PlayerBase>(GetLocalPlayerRecord().actor), component.m_hovered, parseInt(args[1])));
			if (component.m_hovered.m_id == id && rendered.findFirst(label) >= 0)
			{
				HWP::Commands::Reply("impacthover PASS: " + (id == "fireball" ? "Fireball" : id) + " popup contains calculated hit damage");
				return;
			}
		}
		HWP::Commands::Reply("impacthover FAIL: calculated hit popup absent");
	}
	string StressText()
	{
		string text = "Native pagination test: Crème brûlée 傷害\n";
		for (int i = 0; i < 60; i++)
			text += "Line " + i + ": recorded damage is not a guaranteed DPS estimate.\n";
		return text + "END: caveat retained.";
	}

	void Check(array<string>@ args)
	{
		string source = StressText();
		auto font = Tweak::ParseStringToFont("text");
		for (int width = 120; width <= 344; width += 224)
		{
			auto pages = HWP::ImpactTips::Pages(source, width, 40);
			string joined;
			for (uint i = 0; i < pages.length(); i++)
			{
				if (!HWP::ImpactTips::TextFits(font, pages[i], width, 40))
				{
					HWP::Commands::Reply("impactcheck FAIL: page overflow");
					return;
				}
				joined += pages[i];
			}
			if (pages.length() < 2 || joined != source)
			{
				HWP::Commands::Reply("impactcheck FAIL: page content lost");
				return;
			}
		}
		auto tip = CreateTitledTooltip(Resources::GetSValue("gui/variable/itemtooltip_common.sval"),
			"Native fit test", "Original tooltip retained.", null, null);
		vec2 beforeSize = tip.GetSize();
		bool oversized = HWP::ItemInsights::TryAppend(tip, source);
		vec2 afterSize = tip.GetSize();
		bool shortFits = HWP::ItemInsights::TryAppend(tip, "Short extension.");
		tip.Cleanup();
		if (oversized || afterSize.x != beforeSize.x || afterSize.y != beforeSize.y || !shortFits)
		{
			HWP::Commands::Reply("impactcheck FAIL: tooltip fit/insertion mismatch");
			return;
		}
		HWP::Commands::Reply("impactcheck PASS: native pagination and tooltip refusal/insertion");
	}

	void OpenStress(array<string>@ args)
	{
		auto gm = cast<BaseGameMode>(g_gameMode);
		gm.m_windowManager.AddWindowObject(GameLabImpactStressInspector(gm.m_guiBuilder));
	}

	void SeedCounter(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		auto player = cast<PlayerBase>(record.actor);
		if (g_inTown || player is null || player.m_skills.isEmpty())
		{
			HWP::Commands::Reply("impactcounter FAIL: mission required");
			return;
		}
		auto skill = player.m_skills[0];
		uint key = HashString("damage-dealt-" + skill.m_skillId);
		int64 before = record.statsRun.GetStatCurr(key);
		Stats::Add(key, 1234, record);
		int64 after = record.statsRun.GetStatCurr(key);
		string text = HWP::ImpactTips::SkillText(skill, record);
		string expected = Resources::GetString(".hwp.impacttips.recorded", {{"damage", formatThousands(after, true)}});
		if (after - before != 1234 || text.findFirst(expected) < 0 || text.findFirst(HWP::ImpactTips::Text("record_scope")) < 0)
			HWP::Commands::Reply("impactcounter FAIL: native run counter mismatch");
		else
			HWP::Commands::Reply("impactcounter PASS: seeded native counter and qualified display agree");
	}

	void HitChecks(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		auto player = cast<PlayerBase>(record.actor);
		Skills::Skill@ weapon;
		Skills::Skill@ fireball;
		for (uint i = 0; i < player.m_skills.length(); i++)
		{
			if (player.m_skills[i].m_type == PlayerSkillType::MainHand)
				@weapon = player.m_skills[i];
			if (player.m_skills[i].m_id == "fireball")
				@fireball = player.m_skills[i];
		}
		if (weapon is null || fireball is null)
		{
			HWP::Commands::Reply("impacthits FAIL: wizard weapon/fireball setup missing");
			return;
		}
		array<SValue@> fetchBefore = player.m_currSkillData;
		int64 recordedBefore = record.statsRun.GetStatCurr(HashString("damage-dealt-" + fireball.m_skillId));
		HWP::ImpactTips::HitDamagePreview spell(player, fireball);
		spell.Read();
		bool restored = fetchBefore.length() == player.m_currSkillData.length();
		for (uint i = 0; restored && i < fetchBefore.length(); i++)
			restored = fetchBefore[i] is player.m_currSkillData[i];
		auto stats = record.currStats;
		float spellMul = player.m_buffs.DamageMul() * stats.DamageMul * fireball.m_modDamageMul
			* (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
		int baseFire = args.isEmpty() ? 80 : parseInt(args[0]);
		int64 expectedFire = damage_round(baseFire * spellMul * stats.FireDamageMul);
		bool spellOk = spell.damage.length() > 0;
		for (uint i = 0; i < spell.damage.length(); i++)
			spellOk = spellOk && spell.damage[i] == expectedFire;
		bool counterUnchanged = recordedBefore == record.statsRun.GetStatCurr(HashString("damage-dealt-" + fireball.m_skillId));
		string text = HWP::ImpactTips::SkillText(fireball, record);
		bool textOk = text.findFirst(formatThousands(expectedFire, true)) >= 0
			&& text.findFirst(HWP::ImpactTips::Text("hit_scope")) >= 0;

		// Controlled native combat calculation, not a natural cast: crits are disabled
		// temporarily and a zero-buff dummy supplies the target-dependent API boundary.
		auto producer = Resources::GetUnitProducer("doodads/generic/target_dummy_normal.unit");
		auto unit = producer.Produce(g_scene, player.m_unit.GetPosition() + vec3(64, 0, 0));
		auto target = cast<Actor>(unit.GetScriptBehavior());
		int oldAttackPower = stats.AttackPower;
		float oldPhysical = stats.PhysicalDamageMul;
		float oldMainCrit = stats.MainHand.CritChance;
		float oldSkillCrit = weapon.m_modCritChance;
		stats.MainHand.CritChance = 0;
		weapon.m_modCritChance = 0;
		bool nativeOk = target !is null;
		for (int trial = 0; target !is null && trial < 2; trial++)
		{
			stats.AttackPower = oldAttackPower + trial * 200;
			stats.PhysicalDamageMul = oldPhysical * (trial == 0 ? 1 : 1.5f);
			HWP::ImpactTips::HitDamagePreview preview(player, weapon);
			DamageInfo raw(player, weapon.m_skillId);
			raw.PhysicalDamage = 23;
			raw.FireDamage = 7;
			int64 calculated = preview.Scale(raw);
			auto applied = player.DamageActor(target, raw);
			int64 nativeDamage = int64(applied.PhysicalDamage) + applied.FireDamage;
			nativeOk = nativeOk && calculated == nativeDamage && applied.Crit == 0;
		}
		stats.AttackPower = oldAttackPower;
		stats.PhysicalDamageMul = oldPhysical;
		stats.MainHand.CritChance = oldMainCrit;
		weapon.m_modCritChance = oldSkillCrit;
		unit.Destroy();
		if (!restored || !counterUnchanged || !spellOk || !textOk || !nativeOk)
			HWP::Commands::Reply("impacthits FAIL: fetch=" + restored + ", counter=" + counterUnchanged
				+ ", spell=" + spellOk + ", text=" + textOk + ", native=" + nativeOk + ", samples=" + spell.damage.length());
		else
			HWP::Commands::Reply("impacthits PASS: live Fireball " + expectedFire + ", native hit scaling, fetch/counters unchanged");
	}
}

class GameLabImpactHoverHost : ScriptWidgetHost
{
	vec2 m_point;
	int m_remaining;
	WindowSkillTrainer@ m_window;
	PickSkillWidget@ m_target;
	uint m_generation;
	GameLabImpactHoverHost(vec2 point, int duration = 2500, WindowSkillTrainer@ window = null, PickSkillWidget@ target = null, uint generation = 0)
	{
		m_point = point;
		m_remaining = duration < 0 ? 0 : (duration > 10000 ? 10000 : duration);
		@m_window = window;
		@m_target = target;
		m_generation = generation;
	}
	void Update(int dt) override
	{
		m_remaining -= dt;
		if (m_remaining <= 0)
			return;
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (gm is null) { m_remaining = 0; return; }
		if (m_window !is null && (gm.m_windowManager is null || gm.m_windowManager.GetCurrentWindow() !is m_window
			|| GameLabImpactTips::trainerTarget !is m_target || GameLabImpactTips::trainerGeneration != m_generation
			|| GameLabImpactTips::trainerDrift))
		{
			m_remaining = 0;
			return;
		}
		gm.m_currInput.MousePos = m_point;
		for (uint i = 0; i < gm.m_mice.length(); i++)
			if (gm.m_mice[i].m_inputGame !is null)
				gm.m_mice[i].m_inputGame.MousePos = m_point;
	}
	void Draw(SpriteBatch& batch, int idt) override {}
	bool ShouldSaveExistance() override { return false; }
	void Stop() override {}
}

class GameLabImpactStressInspector : HWPImpactInspector
{
	GameLabImpactStressInspector(GUIBuilder@ builder) { super(builder); }

	void Refresh() override
	{
		m_refresh = 250;
		Resize();
		m_sourceText = GameLabImpactTips::StressText();
		@m_pages = HWP::ImpactTips::Pages(m_sourceText, m_width - 16, m_textHeight);
		DrawPage();
	}
}

namespace Modules
{
	class GameLabImpactTipsChecksModule : Module
	{
		void UpdateFrame(int ms, GameInput& gameInput, MenuInput& menuInput, bool paused) override
		{
			GameLabImpactTips::ObserveTrainer(ms, paused);
			GameLabImpactSkillSweep::UpdateHost(ms);
		}

		GameLabImpactTipsChecksModule()
		{
			super("gamelab-impacttips-checks");
			GameLabImpactCoverage::Init();
			GameLabImpactItemSkill::Init();
			GameLabImpactFamilyChecks::Init();
			GameLabImpactAdditionalChecks::Init();
			GameLabImpactExpandedFamilyChecks::Init();
			GameLabImpactSkillSweep::Init();
			GameLabImpactItemSweep::Init();
			GameLabImpactUiSweep::Init();
			GameLabImpactStashChecks::Init();
			GameLabImpactWeaponMenuChecks::Init();
			GameLabImpactSpiritWolvesChecks::Init();
			GameLabImpactHudSweep::Init();
			GameLabImpactSecondarySkill::Init();
			HWP::Commands::Register("impactcheck", ": native pagination test", HWP::Commands::Handler(GameLabImpactTips::Check));
			HWP::Commands::Register("impactstress", ": synthetic paged inspector", HWP::Commands::Handler(GameLabImpactTips::OpenStress));
			HWP::Commands::Register("impactcounter", ": seed and compare a mission counter", HWP::Commands::Handler(GameLabImpactTips::SeedCounter));
			HWP::Commands::Register("impacthits", ": read-only preview and controlled native damage checks", HWP::Commands::Handler(GameLabImpactTips::HitChecks));
			HWP::Commands::Register("impacthoverpoint", ": locate the live Fireball HUD icon", HWP::Commands::Handler(GameLabImpactTips::HoverPoint));
			HWP::Commands::Register("impacthovercheck", ": inspect the real HUD popup", HWP::Commands::Handler(GameLabImpactTips::HoverCheck));
			HWP::Commands::Register("impactsorcerer", ": check Sorcerer hit preview", HWP::Commands::Handler(GameLabImpactTips::SorcererCheck));
			HWP::Commands::Register("impactinspectskill", ": open inspector on a skill", HWP::Commands::Handler(GameLabImpactTips::OpenSorcererInspector));
			HWP::Commands::Register("impactinspectcheck", ": check inspector title and hit", HWP::Commands::Handler(GameLabImpactTips::CheckSorcererInspector));
			HWP::Commands::Register("impactraw", ": check classless effect safety", HWP::Commands::Handler(GameLabImpactTips::CheckRawSafety));
			HWP::Commands::Register("impactranks", ": check native skill tooltip ranks", HWP::Commands::Handler(GameLabImpactTips::CheckNativeRanks));
			HWP::Commands::Register("impacttrainer", ": check the hovered native trainer tooltip", HWP::Commands::Handler(GameLabImpactTips::CheckTrainer));
			HWP::Commands::Register("impactcompare", ": check central native comparison constructor", HWP::Commands::Handler(GameLabImpactTips::CheckNativeComparison));
			HWP::Commands::Register("impactweapon", ": check native equipped weapon tooltip", HWP::Commands::Handler(GameLabImpactTips::CheckNativeWeapon));
		}
	}
}
