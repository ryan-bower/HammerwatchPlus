namespace GameLabImpactWeaponMenuChecks
{
	PlayerMenu@ menu;
	PlayerMenuModificationsTab@ tab;
	PlayerRecord@ record;
	PlayerBase@ player;
	SkillWidget@ target;
	Skills::Skill@ skill;
	Equipment::Equipment@ item;
	array<Equipment::Equipment@> equipment;
	array<uint> equipmentHashes;
	array<int> equipmentLevels;
	array<Skills::Skill@> skills;
	array<Skills::Skill@> itemSkills;
	array<SValue@> fetch;
	array<int64> counters;
	array<int64> itemCounters;
	array<string> pickedKeys, comboKeys, tempKeys;
	array<int> pickedLevels, comboLevels, tempLevels;
	string kind, itemId;
	vec2 point;
	int remaining;
	int stable;
	bool passed;
	HoverHost@ host;
	BaseGameMode@ hostMode;

	void SnapshotDict(dictionary@ values, array<string>@ keys, array<int>@ levels)
	{
		keys = values.getKeys();
		levels.resize(0);
		for (uint i = 0; i < keys.length(); i++) { int value = 0; values.get(keys[i], value); levels.insertLast(value); }
	}

	bool SameDict(dictionary@ values, array<string>@ keys, array<int>@ levels)
	{
		if (values.getKeys().length() != keys.length()) return false;
		for (uint i = 0; i < keys.length(); i++) { int value = 0; if (!values.get(keys[i], value) || value != levels[i]) return false; }
		return true;
	}

	Skills::Skill@ WidgetSkill(SkillWidget@ w)
	{
		if (w is null) return null;
		Skills::Skill@ s = w.m_skill;
		if (s is null) @s = w.m_plrSkill;
		if (s is null) @s = w.m_passiveSkill;
		return s;
	}

	bool StateUnchanged()
	{
		if (record is null || player is null || GetLocalPlayerRecord() !is record || record.actor !is player
			|| equipment.length() != record.equipped.m_items.length() || fetch.length() != player.m_currSkillData.length()
			|| skills.length() != player.m_skills.length() || itemSkills.length() != player.m_skillsItems.length()) return false;
		for (uint i = 0; i < equipment.length(); i++)
		{
			if (equipment[i] !is record.equipped.m_items[i]) return false;
			auto gear = cast<Equipment::Item>(equipment[i]);
			if (gear !is null && (gear.GetIDHash() != equipmentHashes[i] || gear.GetItemLevel() != equipmentLevels[i])) return false;
		}
		for (uint i = 0; i < fetch.length(); i++) if (fetch[i] !is player.m_currSkillData[i]) return false;
		for (uint i = 0; i < skills.length(); i++)
			if (skills[i] !is player.m_skills[i] || counters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId))) return false;
		for (uint i = 0; i < itemSkills.length(); i++)
			if (itemSkills[i] !is player.m_skillsItems[i] || itemCounters[i] != record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId))) return false;
		return SameDict(record.pickedSkills, pickedKeys, pickedLevels) && SameDict(record.pickedComboSkills, comboKeys, comboLevels)
			&& SameDict(record.pickedTempSkills, tempKeys, tempLevels);
	}

	bool CurrentTarget()
	{
		if (tab is null || target is null || !target.m_hovering) return false;
		auto current = tab.m_input.GetCurrentInteractable();
		if (current is target) return true;
		auto scroll = cast<ScrollbarWidget>(current);
		return scroll !is null && scroll.m_input.GetCurrentInteractable() is target;
	}

	bool PanelMatches()
	{
		auto root = tab.m_widget;
		auto icon = cast<SkillWidget>(root.GetWidgetById("skill-icon"));
		auto title = cast<TextWidget>(root.GetWidgetById("skill-title"));
		auto desc = cast<TextWidget>(root.GetWidgetById("skill-description"));
		auto def = Item::ItemSkillDef::Get(skill.m_skillId);
		if (icon is null || title is null || desc is null || def is null) return false;
		string name = Resources::GetString(skill.m_name);
		string text = Resources::GetString(def.m_description);
		return !name.isEmpty() && !text.isEmpty() && title.m_str == name && desc.m_str.findFirst(text) >= 0
			&& icon.m_visible && icon.m_item is item && WidgetSkill(icon) is skill;
	}

	class HoverHost : ScriptWidgetHost
	{
		void Update(int dt) override
		{
			if (remaining <= 0) return;
			remaining -= dt;
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (gm is null || gm.m_windowManager is null) { remaining = 0; print("[impactweaponmenu] FAIL game-mode"); return; }
			bool active = gm.m_windowManager.GetCurrentWindow() is menu && menu.m_tabSystem.GetCurrentTab() is tab;
			bool hover = active && CurrentTarget() && target.m_item is item && WidgetSkill(target) is skill;
			bool noPopup = gm.m_windowManager.m_tooltip is null && !target.m_showTooltip;
			bool state = StateUnchanged();
			if (!passed)
			{
				if (hover && noPopup && state) stable++; else stable = 0;
				if (stable >= 2) { passed = true; print("[impactweaponmenu] hover PASS native_popup_disabled kind=" + kind + " skill=" + skill.m_id + " item=" + itemId + " widget=" + target.m_id + " state=true"); }
			}
			if (remaining <= 0 && !passed) print("[impactweaponmenu] TIMEOUT kind=" + kind + " active=" + active + " hover=" + hover + " no_popup=" + noPopup + " state=" + state);
			gm.m_currInput.MousePos = point;
			for (uint i = 0; i < gm.m_mice.length(); i++) if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
		}
		void Draw(SpriteBatch& batch, int idt) override {}
		bool ShouldSaveExistance() override { return false; }
		void Stop() override {}
	}

	void Command(array<string>@ args)
	{
		if (args.length() == 1 && args[0] == "panel")
		{
			auto gm = cast<BaseGameMode>(g_gameMode);
			bool active = gm !is null && gm.m_windowManager !is null && gm.m_windowManager.GetCurrentWindow() is menu
				&& menu.m_tabSystem.GetCurrentTab() is tab;
			bool panel = active && target !is null && WidgetSkill(target) is skill && target.m_item is item && PanelMatches();
			bool state = StateUnchanged();
			bool ok = passed && remaining > 0 && panel && state;
			HWP::Commands::Reply("impactweaponmenu panel " + (ok ? "PASS" : "FAIL") + " kind=" + kind + " skill=" + (skill is null ? "null" : skill.m_id) + " item=" + itemId + " panel=" + panel + " state=" + state);
			return;
		}
		if (args.length() != 2 || args[0] != "prepare" || (args[1] != "mainhand" && args[1] != "offhand"))
		{ HWP::Commands::Reply("impactweaponmenu FAIL usage: prepare mainhand|offhand or panel"); return; }
		remaining = 0; passed = false; stable = 0;
		auto gm = cast<BaseGameMode>(g_gameMode);
		@record = GetLocalPlayerRecord();
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		@menu = gm is null || gm.m_windowManager is null ? null : cast<PlayerMenu>(gm.m_windowManager.GetCurrentWindow());
		@tab = menu is null ? null : cast<PlayerMenuModificationsTab>(menu.m_tabSystem.GetCurrentTab());
		if (player is null || tab is null || tab.m_widget is null || record.equipped is null)
		{ HWP::Commands::Reply("impactweaponmenu FAIL player or mods tab absent"); return; }
		auto list = tab.m_widget.GetWidgetById("skill-list");
		auto content = tab.m_widget.GetWidgetById("skills-content");
		if (list is null || content is null || !content.m_visible || list.m_children.length() > 32)
		{ HWP::Commands::Reply("impactweaponmenu FAIL skill list unavailable or exceeds 32"); return; }
		kind = args[1];
		@item = record.equipped.m_items[kind == "mainhand" ? EquippedItemsSlots::MainHand : EquippedItemsSlots::OffHand];
		auto gear = cast<Equipment::Item>(item);
		if (gear is null || gear.baseItem is null) { HWP::Commands::Reply("impactweaponmenu FAIL equipped item absent"); return; }
		itemId = gear.baseItem.m_id;
		@target = null; @skill = null;
		uint matches = 0;
		for (uint i = 0; i < list.m_children.length(); i++)
		{
			auto w = cast<SkillWidget>(list.m_children[i]);
			auto s = WidgetSkill(w);
			if (w is null || s is null) continue;
			print("[impactweaponmenu:row] index=" + i + " widget=" + w.m_id + " skill=" + s.m_id + " item_match=" + (w.m_item is item) + " show_tooltip=" + w.m_showTooltip);
			if (w.m_item is item && s.m_equipmentSource is item && s.m_owner is player
				&& s.m_type == (kind == "mainhand" ? PlayerSkillType::MainHand : PlayerSkillType::OffHand))
			{ @target = w; @skill = s; matches++; }
		}
		if (matches != 1 || target is null || !target.m_visible || target.m_showTooltip || Item::ItemSkillDef::Get(skill.m_skillId) is null)
		{ HWP::Commands::Reply("impactweaponmenu FAIL unique native item skill or disabled popup missing matches=" + matches); return; }
		equipment = record.equipped.m_items; skills = player.m_skills; itemSkills = player.m_skillsItems; fetch = player.m_currSkillData;
		equipmentHashes.resize(0); equipmentLevels.resize(0);
		for (uint i = 0; i < equipment.length(); i++)
		{
			auto equippedItem = cast<Equipment::Item>(equipment[i]);
			equipmentHashes.insertLast(equippedItem is null ? 0 : equippedItem.GetIDHash());
			equipmentLevels.insertLast(equippedItem is null ? 0 : equippedItem.GetItemLevel());
		}
		counters.resize(0); itemCounters.resize(0);
		for (uint i = 0; i < skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[i].m_skillId)));
		for (uint i = 0; i < itemSkills.length(); i++) itemCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + itemSkills[i].m_skillId)));
		SnapshotDict(record.pickedSkills, pickedKeys, pickedLevels); SnapshotDict(record.pickedComboSkills, comboKeys, comboLevels); SnapshotDict(record.pickedTempSkills, tempKeys, tempLevels);
		point = (menu.m_origin + target.m_origin + vec2(target.m_width / 2.0f, target.m_height / 2.0f)) * gm.m_wndScale;
		point = vec2(int(point.x), int(point.y));
		remaining = 10000;
		if (host is null || hostMode !is gm) { @host = HoverHost(); @hostMode = gm; gm.m_widgetScriptHosts.insertLast(host); }
		HWP::Commands::Reply("impactweaponmenu READY " + kind + " x=" + int(point.x) + " y=" + int(point.y) + " widget=" + target.m_id + " skill=" + skill.m_id + " item=" + itemId + " scope=hover-driven-panel native_click_not_applicable=true");
	}

	void Init() { HWP::Commands::Register("impactweaponmenu", ": observe native item skill menu", HWP::Commands::Handler(Command)); }
}
