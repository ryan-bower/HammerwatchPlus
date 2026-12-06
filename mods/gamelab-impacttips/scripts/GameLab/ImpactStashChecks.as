namespace GameLabImpactStashChecks
{
	PlayerStashWindow@ window;
	StashItemWidget@ target;
	Item::Item@ item;
	PlayerRecord@ record;
	PlayerBase@ player;
	TownStashTab@ stash;
	class TabSnapshot { TownStashTab@ tab; array<Equipment::Equipment@> items; }
	array<TabSnapshot@> tabs;
	uint tabIndex;
	array<Equipment::Equipment@> stored, equipped, inventory;
	array<SValue@> fetch;
	array<int64> counters, itemCounters;
	string original, expected, kind, itemId;
	vec2 point;
	int remaining, stable;
	float hp, mana;
	int attackPower, spellPower;
	uint completed, comparisons;
	bool reported, comparison, fallback;
	ITooltip@ previous;
	HoverHost@ host;
	BaseGameMode@ hostMode;

	bool StateUnchanged()
	{
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (gm is null || gm.m_windowManager is null || gm.m_windowManager.GetCurrentWindow() !is window
			|| record is null || GetLocalPlayerRecord() !is record || player is null || record.actor !is player
			|| stash is null || window.m_currTownStashTab !is stash || window.m_tabIndex != tabIndex
			|| window.m_townStash is null || window.m_townStash.m_tabs.length() != tabs.length()
			|| float(record.hp) != hp || float(record.mana) != mana || record.currStats.AttackPower != attackPower || record.currStats.SpellPower != spellPower
			|| stash.m_items.length() != stored.length() || record.equipped.m_items.length() != equipped.length()
			|| record.equipInventory.m_items.length() != inventory.length() || player.m_currSkillData.length() != fetch.length()
			|| player.m_skills.length() != counters.length() || player.m_skillsItems.length() != itemCounters.length()) return false;
		for (uint i = 0; i < stored.length(); i++) if (stash.m_items[i] !is stored[i]) return false;
		for (uint i = 0; i < tabs.length(); i++)
		{
			if (window.m_townStash.m_tabs[i] !is tabs[i].tab || tabs[i].tab.m_items.length() != tabs[i].items.length()) return false;
			for (uint j = 0; j < tabs[i].items.length(); j++) if (tabs[i].tab.m_items[j] !is tabs[i].items[j]) return false;
		}
		for (uint i = 0; i < equipped.length(); i++) if (record.equipped.m_items[i] !is equipped[i]) return false;
		for (uint i = 0; i < inventory.length(); i++) if (record.equipInventory.m_items[i] !is inventory[i]) return false;
		for (uint i = 0; i < fetch.length(); i++) if (player.m_currSkillData[i] !is fetch[i]) return false;
		for (uint i = 0; i < counters.length(); i++) if (record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)) != counters[i]) return false;
		for (uint i = 0; i < itemCounters.length(); i++) if (record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skillsItems[i].m_skillId)) != itemCounters[i]) return false;
		return true;
	}

	bool CurrentTarget()
	{
		if (window is null || target is null || !target.m_hovering) return false;
		auto current = window.m_input.GetCurrentInteractable();
		if (current is target) return true;
		auto scroll = cast<ScrollbarWidget>(current);
		return scroll !is null && scroll.m_input.GetCurrentInteractable() is target;
	}

	bool NativeTitle(ToolTip@ tip, Item::Item@ paneItem)
	{
		if (tip is null || tip.m_blocks is null || tip.m_blocks.m_blocks.length() == 0 || paneItem is null) return false;
		auto title = cast<ScalableBlocks::TitleBlock>(tip.m_blocks.m_blocks[0]);
		return title !is null && title.m_sTitle.findFirst(paneItem.GetName()) >= 0;
	}

	class HoverHost : ScriptWidgetHost
	{
		void Update(int dt) override
		{
			if (remaining <= 0) return;
			remaining -= dt;
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (gm is null || gm.m_windowManager is null) { remaining = 0; print("[impactstash] FAIL game mode absent"); return; }
			bool active = gm.m_windowManager.GetCurrentWindow() is window;
			if (!active || target is null || target.m_parent is null || target.m_item !is item)
			{
				remaining = 0;
				if (!reported) print("[impactstash] FAIL window or target changed kind=" + kind);
				return;
			}
			auto tip = gm.m_windowManager.m_tooltip;
			if (comparison)
			{
				if (fallback)
				{
					auto single = cast<ToolTip>(tip);
					string text = GameLabImpactTips::TooltipText(single);
					bool ok = CurrentTarget() && target.m_item is item && record.equipped.m_items[EquippedItemsSlots::Head] is null
						&& single !is null && single.m_insightItem is item && tip is HWP::ItemInsights::g_latest
						&& NativeTitle(single, item) && !original.isEmpty() && text.findFirst(original) >= 0
						&& !expected.isEmpty() && text.findFirst(expected) >= 0 && StateUnchanged();
					if (ok && tip is previous) stable++; else stable = ok ? 1 : 0;
					@previous = tip;
					if (stable >= 2 && !reported)
					{
						comparisons++;
						print("[impactstash] comparison PASS kind=town item=" + itemId + " comparison_kind=empty-match-fallback comparisons=" + comparisons);
						reported = true;
					}
					if (remaining <= 0 && !reported) print("[impactstash] TIMEOUT empty-match-fallback state=" + StateUnchanged());
					gm.m_currInput.MousePos = point;
					for (uint i = 0; i < gm.m_mice.length(); i++) if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
					return;
				}
				auto compare = cast<CompareItemTooltip>(tip);
				auto main = record.equipped.m_items[EquippedItemsSlots::MainHand];
				bool hovered = CurrentTarget() && target.m_item is item;
				bool panes = compare !is null && main !is null && compare.m_tooltipHover !is null && compare.m_tooltipMain !is null
					&& compare.m_tooltipHover.m_insightItem is item && compare.m_tooltipMain.m_insightItem is main
					&& NativeTitle(compare.m_tooltipHover, item) && NativeTitle(compare.m_tooltipMain, main)
					&& !GameLabImpactTips::TooltipText(compare.m_tooltipHover).isEmpty()
					&& !GameLabImpactTips::TooltipText(compare.m_tooltipMain).isEmpty() && tip is HWP::ItemInsights::g_latest;
				bool details = false;
				if (panes)
				{
					string text = GameLabImpactTips::TooltipText(compare.m_tooltipHover);
					float width = HWP::ItemInsights::ComparisonWidth(compare);
					details = !HWP::ItemInsights::Fits(compare, 0, width) || expected.isEmpty() || text.findFirst(expected) >= 0
						|| (!HWP::ItemInsights::g_detailsHint.isEmpty() && text.findFirst(HWP::ItemInsights::g_detailsHint) >= 0);
				}
				bool ok = hovered && panes && details && StateUnchanged();
				if (ok && tip is previous) stable++; else stable = ok ? 1 : 0;
				@previous = tip;
				if (stable >= 2 && !reported)
				{
					comparisons++;
					auto mainGenerated = cast<Equipment::Item>(main);
					string mainId = mainGenerated is null || mainGenerated.baseItem is null ? "unknown" : mainGenerated.baseItem.m_id;
					print("[impactstash] comparison PASS kind=town item=" + itemId + " comparisons=" + comparisons);
					print("[impactstash:context] {\"kind\":\"town-comparison\",\"item_id\":\"" + itemId + "\",\"item_type\":\"" + Reflect::GetTypeName(item) + "\",\"main_id\":\"" + mainId + "\",\"main_type\":\"" + Reflect::GetTypeName(main) + "\",\"comparisons\":" + comparisons + "}");
					reported = true;
				}
				if (remaining <= 0 && !reported) print("[impactstash] TIMEOUT comparison hovered=" + hovered + " panes=" + panes + " details=" + details + " state=" + StateUnchanged());
				gm.m_currInput.MousePos = point;
				for (uint i = 0; i < gm.m_mice.length(); i++) if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
				return;
			}
			auto actual = cast<ToolTip>(tip);
			string text = GameLabImpactTips::TooltipText(actual);
			bool native = !original.isEmpty() && text.findFirst(original) >= 0;
			bool details = expected.isEmpty() || text.findFirst(expected) >= 0 || (!HWP::ItemInsights::g_detailsHint.isEmpty() && text.findFirst(HWP::ItemInsights::g_detailsHint) >= 0);
			bool hovered = active && CurrentTarget() && target.m_item is item;
			bool ok = hovered && actual !is null && actual.m_insightItem is item && tip is HWP::ItemInsights::g_latest && native && details && StateUnchanged();
			if (ok && tip is previous) stable++; else stable = ok ? 1 : 0;
			@previous = tip;
			if (stable >= 2 && !reported)
			{
				completed++;
				print("[impactstash] hover PASS kind=" + kind + " item=" + itemId + " completed=" + completed + " tab=" + tabIndex);
				print("[impactstash:context] {\"kind\":\"" + kind + "\",\"item_id\":\"" + itemId + "\",\"item_type\":\"" + Reflect::GetTypeName(item) + "\",\"widget_type\":\"" + Reflect::GetTypeName(target) + "\",\"completed\":" + completed + "}");
				reported = true;
			}
			if (remaining <= 0 && !reported) print("[impactstash] TIMEOUT kind=" + kind + " active=" + active + " hovered=" + hovered + " native=" + native + " details=" + details + " state=" + StateUnchanged());
			gm.m_currInput.MousePos = point;
			for (uint i = 0; i < gm.m_mice.length(); i++) if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
		}
		void Draw(SpriteBatch& batch, int idt) override {}
		bool ShouldSaveExistance() override { return false; }
		void Stop() override {}
	}

	void Command(array<string>@ args)
	{
		remaining = 0;
		if (args.length() == 1 && args[0] == "compare")
		{
			auto gear = cast<Equipment::Equipment>(item);
			string slot = gear is null ? "" : Equipment::SlotToString(gear.GetSlot());
			if (!reported || comparison || kind != "town" || target is null || gear is null || (slot != "mainhand" && slot != "head") || !StateUnchanged()
				|| (slot == "head" && (record.equipped.m_items[EquippedItemsSlots::Head] !is null || expected != HWP::ImpactTips::Text("unsupported_short"))))
			{ HWP::Commands::Reply("impactstash FAIL: town comparison hover not prepared"); return; }
			fallback = slot == "head";
			comparison = true; reported = false; stable = 0; @previous = null; remaining = 10000;
			HWP::Commands::Reply("impactstash READY comparison"); return;
		}
		if ((args.length() != 2 && args.length() != 3) || args[0] != "prepare" || (args[1] != "town" && args[1] != "equipped" && args[1] != "inventory") || (args.length() == 3 && (args[1] != "town" || (args[2] != "head" && args[2] != "mainhand"))))
		{ HWP::Commands::Reply("impactstash FAIL: usage prepare town [head|mainhand], equipped, inventory or compare"); return; }
		auto gm = cast<BaseGameMode>(g_gameMode);
		@window = gm is null || gm.m_windowManager is null ? null : cast<PlayerStashWindow>(gm.m_windowManager.GetCurrentWindow());
		@record = GetLocalPlayerRecord();
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		if (window is null || window.m_widget is null || player is null || record.equipped is null || record.equipInventory is null || window.m_currTownStashTab is null || HWP::ItemInsights::g_provider is null || !HWP::ItemInsights::g_provider.Enabled())
		{ HWP::Commands::Reply("impactstash FAIL: window, state or provider absent"); return; }
		kind = args[1];
		Widget@ group = window.m_widget.GetWidgetById(kind == "town" ? "stash-inventory" : kind == "inventory" ? "player-inventory" : "equipment-group");
		Widget@ content = window.m_widget.GetWidgetById(kind == "town" ? "withdraw-content" : "deposit-content");
		if (group is null || content is null || !content.m_visible || !group.m_visible || group.m_children.length() > 128)
		{ HWP::Commands::Reply("impactstash FAIL: group hidden, missing or over cap"); return; }
		@target = null;
		for (uint i = 0; i < group.m_children.length(); i++)
		{
			auto candidate = cast<StashItemWidget>(group.m_children[i]);
			if (candidate is null || !candidate.m_visible || candidate.m_item is null || candidate.m_mirroredIcon) continue;
			if (kind == "town" && candidate.m_type != ItemWidgetType::StashTown) continue;
			if (kind == "town" && args.length() == 3)
			{
				auto gear = cast<Equipment::Equipment>(candidate.m_item);
				if (gear is null || Equipment::SlotToString(gear.GetSlot()) != args[2]) continue;
			}
			if (kind == "equipped" && (candidate.m_type != ItemWidgetType::StashPlayerEquipped || candidate.m_id != "mainhand")) continue;
			if (kind == "inventory" && candidate.m_type != ItemWidgetType::StashPlayerInventory) continue;
			@target = candidate; break;
		}
		if (target is null) { HWP::Commands::Reply("impactstash FAIL: populated target absent"); return; }
		@item = target.m_item;
		auto generated = cast<Equipment::Item>(item);
		if (generated is null || generated.baseItem is null) { HWP::Commands::Reply("impactstash FAIL: item identity absent"); return; }
		itemId = generated.baseItem.m_id;
		@stash = window.m_currTownStashTab;
		if (window.m_townStash is null || window.m_townStash.m_tabs.length() != 2 || window.m_tabIndex >= 2 || window.m_townStash.m_tabs[window.m_tabIndex] !is stash)
		{ HWP::Commands::Reply("impactstash FAIL: expected two tabs and current identity"); return; }
		tabIndex = window.m_tabIndex; tabs.resize(0);
		for (uint i = 0; i < window.m_townStash.m_tabs.length(); i++)
		{
			TabSnapshot snap; @snap.tab = window.m_townStash.m_tabs[i];
			if (snap.tab is null) { HWP::Commands::Reply("impactstash FAIL: null tab"); return; }
			snap.items = snap.tab.m_items; tabs.insertLast(snap);
		}
		if (kind == "town")
		{
			bool found = false;
			for (uint i = 0; i < stash.m_items.length(); i++) if (stash.m_items[i] is item) found = true;
			if (!found) { HWP::Commands::Reply("impactstash FAIL: target not in current tab"); return; }
		}
		stored = stash.m_items; equipped = record.equipped.m_items; inventory = record.equipInventory.m_items; fetch = player.m_currSkillData;
		hp = float(record.hp); mana = float(record.mana); attackPower = record.currStats.AttackPower; spellPower = record.currStats.SpellPower;
		counters.resize(0); itemCounters.resize(0);
		for (uint i = 0; i < player.m_skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)));
		for (uint i = 0; i < player.m_skillsItems.length(); i++) itemCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skillsItems[i].m_skillId)));
		HWP::ItemInsights::Provider@ provider = HWP::ItemInsights::g_provider;
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		expected = provider.Describe(item, record);
		HWP::ItemInsights::Set(null);
		auto baseline = cast<ToolTip>(Item::BuildItemTooltip(item, target.GetPrice(), target.GetStackCount(), target.m_itemActive));
		HWP::ItemInsights::Set(provider); @HWP::ItemInsights::g_latest = latest;
		original = GameLabImpactTips::TooltipText(baseline);
		if (baseline !is null) baseline.Cleanup();
		if (original.isEmpty() || !StateUnchanged()) { HWP::Commands::Reply("impactstash FAIL: native baseline or state"); return; }
		vec4 rect = target.GetRect();
		point = (window.m_origin + vec2(rect.x + rect.z / 2.0f, rect.y + rect.w / 2.0f)) * gm.m_wndScale;
		point = vec2(int(point.x), int(point.y));
		comparison = false; reported = false; stable = 0; @previous = null; remaining = 10000;
		if (host is null || hostMode !is gm) { @host = HoverHost(); @hostMode = gm; gm.m_widgetScriptHosts.insertLast(host); }
		HWP::Commands::Reply("impactstash READY " + kind + " x=" + int(point.x) + " y=" + int(point.y) + " item=" + itemId);
	}

	void Init() { HWP::Commands::Register("impactstash", ": observe real stash hover", HWP::Commands::Handler(Command)); }
}
