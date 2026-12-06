namespace GameLabImpactHudSweep
{
	PlayerRecord@ record;
	PlayerBase@ player;
	HUDPlayer@ component;
	SkillWidget@ target;
	Skills::Skill@ skill;
	Item::Item@ item;
	array<Equipment::Equipment@> equipment;
	array<Skills::Skill@> skills, itemSkills;
	array<SValue@> fetch;
	array<int64> counters, itemCounters;
	array<string> pickedKeys, comboKeys, tempKeys;
	array<int> pickedLevels, comboLevels, tempLevels;
	float hp, mana;
	vec2 point;
	string requested, itemId, nativeText, hitText, classification;
	int rank, remaining, stable;
	uint visited, eligible, unavailable, passive, covered;
	bool truncated, reported;
	HoverHost@ host;
	BaseGameMode@ hostMode;

	Skills::Skill@ Bound(SkillWidget@ w)
	{
		if (w.m_plrSkill !is null) return w.m_plrSkill;
		return w.m_skill;
	}

	bool StateUnchanged()
	{
		if (record is null || player is null || GetLocalPlayerRecord() !is record || record.actor !is player
			|| record.hp != hp || record.mana != mana || record.equipped.m_items.length() != equipment.length()
			|| player.m_currSkillData.length() != fetch.length() || player.m_skills.length() != skills.length()
			|| player.m_skillsItems.length() != itemSkills.length()) return false;
		for (uint i = 0; i < equipment.length(); i++) if (equipment[i] !is record.equipped.m_items[i]) return false;
		for (uint i = 0; i < fetch.length(); i++) if (fetch[i] !is player.m_currSkillData[i]) return false;
		for (uint i = 0; i < skills.length(); i++)
			if (skills[i] !is player.m_skills[i] || counters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId))) return false;
		for (uint i = 0; i < itemSkills.length(); i++)
			if (itemSkills[i] !is player.m_skillsItems[i] || itemCounters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId))) return false;
		return GameLabImpactWeaponMenuChecks::SameDict(record.pickedSkills, pickedKeys, pickedLevels)
			&& GameLabImpactWeaponMenuChecks::SameDict(record.pickedComboSkills, comboKeys, comboLevels)
			&& GameLabImpactWeaponMenuChecks::SameDict(record.pickedTempSkills, tempKeys, tempLevels);
	}

	void Enumerate(Widget@ w, bool visible, const string &in parent, int depth = 0)
	{
		if (w is null) return;
		if (depth > 16) { truncated = true; return; }
		visible = visible && w.m_visible;
		auto icon = cast<SkillWidget>(w);
		if (icon !is null)
		{
			if (visited >= 32) { truncated = true; return; }
			visited++;
			auto bound = Bound(icon);
			bool isPassive = bound is null && icon.m_passiveSkill !is null;
			bool usable = visible && icon.Enabled() && bound !is null && bound.m_owner is player;
			if (isPassive) passive++; else if (!usable) unavailable++; else eligible++;
			string id = bound is null ? "none" : bound.m_id;
			print("[impacthud:row] widget=" + icon.m_id + " parent=" + parent + " skill=" + id + " visible=" + visible + " eligible=" + usable + " passive=" + isPassive + " item=" + (icon.m_item is null ? "none" : "bound"));
			if (usable && target is null && (id == requested || parent == requested)) @target = icon;
		}
		for (uint i = 0; i < w.m_children.length(); i++) Enumerate(w.m_children[i], visible, w.m_id, depth + 1);
	}

	class HoverHost : ScriptWidgetHost
	{
		void Update(int dt) override
		{
			if (remaining <= 0) return;
			remaining -= dt;
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (gm is null || gm.m_windowManager is null) { remaining = 0; print("[impacthud] FAIL game-mode"); return; }
			auto hud = GetHUD();
			HWPImpactSkillHUD@ overlay;
			for (uint i = 0; hud !is null && i < hud.m_components.length(); i++)
			{
				@overlay = cast<HWPImpactSkillHUD>(hud.m_components[i]);
				if (overlay !is null) break;
			}
			string text = overlay is null ? "" : GameLabImpactTips::TooltipText(overlay.m_tip);
			// Live values (cooldown remaining) change between the command and the hover:
			// compare against the text as it reads now, like the overlay's own refresh.
			string expected = HWP::ImpactTips::SkillText(skill, record);
			if (!expected.isEmpty()) hitText = expected;
			bool match = !text.isEmpty() && ((!hitText.isEmpty() && text.findFirst(hitText) >= 0)
				|| (!HWP::ItemInsights::g_detailsHint.isEmpty() && text.findFirst(HWP::ItemInsights::g_detailsHint) >= 0));
			bool active = gm.m_windowManager.GetCurrentWindow() is null && component.IsVisible() && target.m_visible
				&& target.Enabled() && Bound(target) is skill && target.m_item is item;
			bool ok = active && overlay !is null && overlay.Under(target, component) is skill
				&& overlay.m_hovered is skill && overlay.m_tip !is null && match && StateUnchanged();
			if (!reported)
			{
				if (ok) stable++; else stable = 0;
				if (stable >= 2)
				{
					covered++; reported = true;
					print("[impacthud] hover PASS target=" + requested + " widget=" + target.m_id + " skill=" + skill.m_id + " item=" + itemId + " rank=" + rank + " route=overlay classification=" + classification + " covered=" + covered + " state=true");
				}
			}
			if (remaining <= 0 && !reported)
			{
				print("[impacthud] TIMEOUT target=" + requested + " active=" + active + " match=" + match + " state=" + StateUnchanged()
					+ " overlay=" + (overlay !is null) + " hovered=" + (overlay !is null && overlay.m_hovered is skill) + " tip=" + (overlay !is null && overlay.m_tip !is null));
				print("[impacthud:text] actual=" + text.substr(0, 400).replace("\n", " | "));
				print("[impacthud:text] expected=" + hitText.substr(0, 400).replace("\n", " | "));
			}
			gm.m_currInput.MousePos = point;
			for (uint i = 0; i < gm.m_mice.length(); i++) if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
		}
		void Draw(SpriteBatch& batch, int idt) override {}
		bool ShouldSaveExistance() override { return false; }
		void Stop() override {}
	}

	void Command(array<string>@ args)
	{
		if (args.length() != 1) { HWP::Commands::Reply("impacthud FAIL: expected skill id or hand slot"); return; }
		auto gm = cast<BaseGameMode>(g_gameMode);
		@record = GetLocalPlayerRecord();
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		auto hud = GetHUD();
		if (gm is null || gm.m_windowManager is null || gm.m_windowManager.GetCurrentWindow() !is null || player is null || hud is null
			|| HWP::SkillInsights::g_provider is null || HWP::SkillInsights::g_itemSkillProvider is null)
		{ HWP::Commands::Reply("impacthud FAIL: HUD, player or provider unavailable"); return; }
		requested = args[0]; @target = null; @component = null;
		visited = 0; eligible = 0; unavailable = 0; passive = 0; truncated = false;
		for (uint i = 0; i < hud.m_components.length(); i++)
		{
			auto part = cast<HUDPlayer>(hud.m_components[i]);
			if (part is null) continue;
			Enumerate(part.m_widget, part.IsVisible(), "root");
			if (target !is null) { @component = part; break; }
		}
		print("[impacthud:coverage] widgets=" + visited + " eligible=" + eligible + " unavailable=" + unavailable + " passive=" + passive + " covered=" + covered + " truncated=" + truncated);
		if (truncated || target is null || component is null) { HWP::Commands::Reply("impacthud FAIL: target unavailable or enumeration truncated target=" + requested); return; }
		@skill = Bound(target); @item = target.m_item;
		if ((requested == "main-hand-slot" || requested == "off-hand-slot") && item is null)
		{ HWP::Commands::Reply("impacthud FAIL: hand skill has no bound item"); return; }
		auto gear = cast<Equipment::Item>(item);
		itemId = gear is null || gear.baseItem is null ? "none" : gear.baseItem.m_id;
		rank = 0;
		auto def = record.playerClass.GetSkillDef(HashString(skill.m_id));
		if (def !is null) rank = record.GetSkillLevel(def);
		equipment = record.equipped.m_items; skills = player.m_skills; itemSkills = player.m_skillsItems; fetch = player.m_currSkillData;
		hp = record.hp; mana = record.mana; counters.resize(0); itemCounters.resize(0);
		for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		for (uint i = 0; i < itemSkills.length(); i++) itemCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId)));
		GameLabImpactWeaponMenuChecks::SnapshotDict(record.pickedSkills, pickedKeys, pickedLevels);
		GameLabImpactWeaponMenuChecks::SnapshotDict(record.pickedComboSkills, comboKeys, comboLevels);
		GameLabImpactWeaponMenuChecks::SnapshotDict(record.pickedTempSkills, tempKeys, tempLevels);
		HWP::SkillInsights::Provider@ provider = HWP::SkillInsights::g_provider;
		HWP::SkillInsights::ItemSkillProvider@ itemProvider = HWP::SkillInsights::g_itemSkillProvider;
		HWP::SkillInsights::Set(null); HWP::SkillInsights::SetItemSkillProvider(null);
		auto baseline = cast<ToolTip>(CreateSkillTooltip(null, skill));
		HWP::SkillInsights::Set(provider); HWP::SkillInsights::SetItemSkillProvider(itemProvider);
		nativeText = GameLabImpactTips::TooltipText(baseline);
		if (baseline !is null) baseline.Cleanup();
		hitText = HWP::ImpactTips::SkillText(skill, record);
		HWP::ImpactTips::HitDamagePreview preview(player, skill);
		preview.Read(); classification = preview.classification;
		if (nativeText.isEmpty() || !StateUnchanged()) { HWP::Commands::Reply("impacthud FAIL: constructor baseline or state"); return; }
		point = (target.m_origin + component.m_offset + vec2(target.m_width, target.m_height) * 0.5f) * component.m_scale * gm.m_wndScale;
		point = vec2(int(point.x), int(point.y));
		remaining = 10000; stable = 0; reported = false;
		if (host is null || hostMode !is gm) { @host = HoverHost(); @hostMode = gm; gm.m_widgetScriptHosts.insertLast(host); }
		HWP::Commands::Reply("impacthud READY target=" + requested + " x=" + int(point.x) + " y=" + int(point.y));
	}
	void Init() { HWP::Commands::Register("impacthud", ": observe actual HUD overlay", HWP::Commands::Handler(Command)); }
}
