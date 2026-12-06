namespace GameLabImpactUiSweep
{
	PlayerMenu@ menu;
	PlayerMenuCharacterTab@ tab;
	EquipmentItemWidget@ target;
	Item::Item@ item;
	PlayerRecord@ record;
	PlayerBase@ player;
	array<Equipment::Equipment@> equipped;
	array<Equipment::Equipment@> inventory;
	array<SValue@> fetch;
	array<int64> counters;
	array<int64> itemCounters;
	string original;
	string expected;
	vec2 point;
	int remaining;
	int stable;
	bool comparison;
	bool reported;
	ITooltip@ previous;
	HoverHost@ host;
	BaseGameMode@ hostMode;
	uint stageCommandCount;
	uint stageSessionCount;
	bool stageCommandCapped;
	bool stageSessionCapped;
	string targetSlot;
	string targetId;
	uint targetIndex;
	uint exercised;

	void Stage(const string &in name)
	{
		if (stageSessionCapped || stageCommandCapped) return;
		if (stageSessionCount >= 1023 || stageCommandCount >= 47)
		{
			print("[impactui:stage] FAIL breadcrumb cap reached");
			stageSessionCount++;
			stageCommandCount++;
			if (stageSessionCount >= 1024) stageSessionCapped = true;
			stageCommandCapped = true;
			return;
		}
		print("[impactui:stage] " + name);
		stageSessionCount++;
		stageCommandCount++;
	}

	void StageEntry()
	{
		stageCommandCount = 0;
		stageCommandCapped = false;
		Stage("command-entry");
	}

	bool StateUnchanged()
	{
		if (record is null || player is null || record.equipped.m_items.length() != equipped.length()
			|| record.equipInventory.m_items.length() != inventory.length() || player.m_currSkillData.length() != fetch.length()
			|| player.m_skills.length() != counters.length() || player.m_skillsItems.length() != itemCounters.length()) return false;
		for (uint i = 0; i < equipped.length(); i++) if (record.equipped.m_items[i] !is equipped[i]) return false;
		for (uint i = 0; i < inventory.length(); i++) if (record.equipInventory.m_items[i] !is inventory[i]) return false;
		for (uint i = 0; i < fetch.length(); i++) if (player.m_currSkillData[i] !is fetch[i]) return false;
		for (uint i = 0; i < counters.length(); i++)
			if (record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)) != counters[i]) return false;
		for (uint i = 0; i < itemCounters.length(); i++)
			if (record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skillsItems[i].m_skillId)) != itemCounters[i]) return false;
		return true;
	}

	bool CurrentTarget()
	{
		if (menu is null || tab is null || target is null || !target.m_hovering) return false;
		auto current = tab.m_input.GetCurrentInteractable();
		if (current is target) return true;
		auto scroll = cast<ScrollbarWidget>(current);
		return scroll !is null && scroll.m_input.GetCurrentInteractable() is target;
	}

	class HoverHost : ScriptWidgetHost
	{
		void Update(int dt) override
		{
			if (remaining <= 0) return;
			remaining -= dt;
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (gm is null || gm.m_windowManager is null) { remaining = 0; print("[impactui] FAIL game mode absent"); return; }
			bool active = gm.m_windowManager.GetCurrentWindow() is menu && menu.m_tabSystem.GetCurrentTab() is tab;
			auto tip = gm.m_windowManager.m_tooltip;
			bool hovered = active && CurrentTarget() && target.m_item is item;
			if (comparison && !reported)
			{
				auto compare = cast<CompareItemTooltip>(tip);
				if (hovered && compare !is null)
				{
					auto gear = cast<Equipment::Equipment>(item);
					auto slot = StringToEquippedItemsSlots(Equipment::SlotToString(gear.GetSlot()));
					bool panes = slot != EquippedItemsSlots::Size && compare.m_tooltipHover !is null && compare.m_tooltipMain !is null
						&& compare.m_tooltipHover.m_insightItem is item
						&& compare.m_tooltipMain.m_insightItem is record.equipped.m_items[slot]
						&& !GameLabImpactTips::TooltipText(compare.m_tooltipHover).isEmpty()
						&& !GameLabImpactTips::TooltipText(compare.m_tooltipMain).isEmpty()
						&& tip is HWP::ItemInsights::g_latest;
					bool ok = panes && StateUnchanged();
					print("[impactui] comparison " + (ok ? "PASS" : "FAIL") + " slot=" + targetSlot + " item=" + targetId + " index=" + targetIndex + " hovered=" + hovered + " panes=" + panes + " state=" + StateUnchanged());
					reported = true;
				}
			}
			else if (!comparison && !reported)
			{
				auto actual = cast<ToolTip>(tip);
				string text = GameLabImpactTips::TooltipText(actual);
				bool native = !original.isEmpty() && text.findFirst(original) >= 0;
				bool details = expected.isEmpty() || text.findFirst(expected) >= 0
					|| (!HWP::ItemInsights::g_detailsHint.isEmpty() && text.findFirst(HWP::ItemInsights::g_detailsHint) >= 0);
				bool ok = hovered && actual !is null && tip is HWP::ItemInsights::g_latest
					&& actual.m_insightItem is item && native && details && StateUnchanged();
				if (ok && tip is previous) stable++; else stable = ok ? 1 : 0;
				@previous = tip;
				if (stable >= 2)
				{
					exercised++;
					print("[impactui] hover PASS kind=" + (target.m_type == ItemWidgetType::Equipped ? "equipped" : "inventory") + " slot=" + targetSlot + " item=" + targetId + " index=" + targetIndex + " native=" + native + " details=" + details + " state=true exercised_total=" + exercised);
					reported = true;
				}
			}
			if (remaining <= 0 && !reported)
				print("[impactui] TIMEOUT comparison=" + comparison + " active=" + active + " hovered=" + hovered + " tooltip=" + (tip is null ? "null" : Reflect::GetTypeName(tip)) + " state=" + StateUnchanged());
			gm.m_currInput.MousePos = point;
			for (uint i = 0; i < gm.m_mice.length(); i++)
				if (gm.m_mice[i].m_inputGame !is null) gm.m_mice[i].m_inputGame.MousePos = point;
		}
		void Draw(SpriteBatch& batch, int idt) override {}
		bool ShouldSaveExistance() override { return false; }
		void Stop() override {}
	}

	void Command(array<string>@ args)
	{
		StageEntry();
		if (args.length() == 1 && args[0] == "compare")
		{
			Stage("compare-target-check");
			if (target is null || target.m_type != ItemWidgetType::Inventory) { HWP::Commands::Reply("impactui FAIL: inventory not prepared"); return; }
			comparison = true; reported = false; remaining = 10000;
			HWP::Commands::Reply("impactui READY comparison"); return;
		}
		if ((args.length() != 2 && args.length() != 3) || args[0] != "prepare" || (args[1] != "equipped" && args[1] != "inventory"))
		{ HWP::Commands::Reply("impactui FAIL: usage prepare equipped|inventory [slot] or compare"); return; }
		string requested = args.length() == 3 ? args[2] : "mainhand";
		if (StringToEquippedItemsSlots(requested) == EquippedItemsSlots::Size || requested == "twohand")
		{ HWP::Commands::Reply("impactui FAIL: invalid slot"); return; }
		auto gm = cast<BaseGameMode>(g_gameMode);
		@record = GetLocalPlayerRecord();
		Stage("record=" + (record is null ? "null" : Reflect::GetTypeName(record)));
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		Stage("player=" + (player is null ? "null" : Reflect::GetTypeName(player)));
		auto currentWindow = gm is null || gm.m_windowManager is null ? null : gm.m_windowManager.GetCurrentWindow();
		Stage("current-window=" + (currentWindow is null ? "null" : Reflect::GetTypeName(currentWindow)));
		@menu = cast<PlayerMenu>(currentWindow);
		Stage("menu-cast=" + (menu is null ? "null" : Reflect::GetTypeName(menu)));
		Stage("tab-lookup");
		@tab = menu is null ? null : cast<PlayerMenuCharacterTab>(menu.m_tabSystem.GetCurrentTab());
		if (player is null || tab is null || record.equipped is null || record.equipInventory is null
			|| HWP::ItemInsights::g_provider is null || !HWP::ItemInsights::g_provider.Enabled())
		{ HWP::Commands::Reply("impactui FAIL: character tab, player or provider absent"); return; }
		@target = null;
		Stage("group-lookup");
		if (tab.m_widget is null) { HWP::Commands::Reply("impactui FAIL: character widget root absent"); return; }
		Widget@ group;
		if (args[1] == "equipped")
			@group = tab.m_widget.GetWidgetById("equipment");
		else
			@group = tab.m_widget.GetWidgetById("equipment-inventory");
		Stage("group-lookup-result=" + (group is null ? "null" : "found"));
		if (group is null) { HWP::Commands::Reply("impactui FAIL: widget group absent or hidden"); return; }
		Stage("group-visibility-before");
		bool groupVisible = group.m_visible;
		Stage("group-visibility-after=" + groupVisible);
		if (!groupVisible) { HWP::Commands::Reply("impactui FAIL: widget group absent or hidden"); return; }
		Stage("group-count");
		uint count = min(group.m_children.length(), uint(128));
		Stage("group-count-result=" + count);
		Widget@ viewport;
		if (args[1] == "inventory") @viewport = tab.m_widget.GetWidgetById("inventory-scroll");
		if (args[1] == "inventory" && viewport is null) { HWP::Commands::Reply("impactui FAIL: inventory viewport unavailable"); return; }
		uint enumerated = 0, empty = 0, unavailable = 0, mirrored = 0;
		for (uint i = 0; i < count; i++)
		{
			if (i < 8) Stage("child-before-cast index=" + i);
			auto slot = cast<EquipmentItemWidget>(group.m_children[i]);
			if (slot is null) continue;
			auto gear = cast<Equipment::Equipment>(slot.m_item);
			auto generated = cast<Equipment::Item>(slot.m_item);
			string id = generated is null || generated.baseItem is null ? "unknown" : generated.baseItem.m_id;
			if (i < 8) Stage("child-before-slot index=" + i);
			string gearSlot = gear is null ? "empty" : Equipment::SlotToString(gear.GetSlot());
			bool duplicate = args[1] == "equipped" && slot.m_id == "offhand" && slot.m_mirroredIcon;
			bool visible = slot.m_visible;
			if (visible && viewport !is null)
			{
				vec4 r = slot.GetRect();
				visible = r.x >= viewport.m_origin.x && r.y >= viewport.m_origin.y
					&& r.x + r.z <= viewport.m_origin.x + viewport.m_width
					&& r.y + r.w <= viewport.m_origin.y + viewport.m_height;
			}
			if (gear is null) empty++; else if (duplicate) mirrored++; else if (!visible) unavailable++; else enumerated++;
			print("[impactui:row] kind=" + args[1] + " index=" + i + " widget=" + slot.m_id + " slot=" + gearSlot + " item=" + id + " visible=" + visible + " mirrored=" + duplicate);
			if (target is null && visible && gear !is null && !duplicate
				&& (args[1] == "equipped" ? slot.m_id == requested : gearSlot == requested))
			{ @target = slot; targetSlot = requested; targetId = id; targetIndex = i; }
		}
		print("[impactui:coverage] kind=" + args[1] + " enumerated=" + enumerated + " exercised_total=" + exercised + " empty=" + empty + " unavailable=" + unavailable + " mirrored=" + mirrored);
		if (group.m_children.length() > count || target is null) { HWP::Commands::Reply("impactui FAIL: rows truncated or target unavailable slot=" + requested); return; }
		@item = target.m_item;
		Stage("snapshot");
		equipped = record.equipped.m_items; inventory = record.equipInventory.m_items; fetch = player.m_currSkillData;
		counters.resize(0);
		for (uint i = 0; i < player.m_skills.length(); i++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skills[i].m_skillId)));
		itemCounters.resize(0);
		for (uint i = 0; i < player.m_skillsItems.length(); i++) itemCounters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + player.m_skillsItems[i].m_skillId)));
		HWP::ItemInsights::Provider@ provider = HWP::ItemInsights::g_provider;
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		Stage("describe");
		expected = provider.Describe(item, record);
		HWP::ItemInsights::Set(null);
		Stage("native-baseline-call");
		auto baseline = cast<ToolTip>(Item::BuildItemTooltip(item, target.GetPrice(), target.GetStackCount(), target.m_itemActive));
		HWP::ItemInsights::Set(provider); @HWP::ItemInsights::g_latest = latest;
		original = GameLabImpactTips::TooltipText(baseline);
		Stage("native-baseline-cleanup");
		if (baseline !is null) baseline.Cleanup();
		if (original.isEmpty() || !StateUnchanged()) { HWP::Commands::Reply("impactui FAIL: baseline or state"); return; }
		Stage("point");
		point = (menu.m_origin + target.m_origin + vec2(target.m_width / 2.0f, target.m_height / 2.0f)) * gm.m_wndScale;
		point = vec2(int(point.x), int(point.y));
		comparison = false; reported = false; stable = 0; @previous = null; remaining = 10000;
		if (host is null || hostMode !is gm)
		{
			@host = HoverHost(); @hostMode = gm;
			gm.m_widgetScriptHosts.insertLast(host);
		}
		Stage("host-attached");
		HWP::Commands::Reply("impactui READY " + args[1] + " x=" + int(point.x) + " y=" + int(point.y));
	}

	void Init() { HWP::Commands::Register("impactui", ": observe real equipment UI hover", HWP::Commands::Handler(Command)); }
}
