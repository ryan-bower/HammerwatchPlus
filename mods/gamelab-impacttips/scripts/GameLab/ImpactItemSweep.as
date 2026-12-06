namespace GameLabImpactItemSweep
{
	const uint LIMIT = 4096;
	const uint PER_FRAME = 8;
	array<Item::Item@> items;
	array<string> ids;
	array<string> origins;
	array<string> factorySources;
	array<string> baseKeys;
	dictionary checkedBases;
	PlayerRecord@ record;
	PlayerBase@ player;
	HWP::ItemInsights::Provider@ provider;
	uint index, failures, tooltipFailures, comparisons, selfComparisons, generation, baseGenerated, baseChecked, baseFailed, variantsGenerated, variantsChecked, affixOverrides, affixExtras;
	bool affixesEnabled;
	array<uint> qualityCounts(4);
	bool active, truncated;

	bool Add(Item::Item@ item, const string &in id, const string &in origin = "loaded", const string &in factory = "", const string &in baseKey = "")
	{
		if (item is null) { truncated = true; return false; }
		for (uint i = 0; i < items.length(); i++)
			if (items[i] is item || ids[i] == id) return false;
		if (items.length() >= LIMIT) { truncated = true; return false; }
		items.insertLast(item); ids.insertLast(id); origins.insertLast(origin); factorySources.insertLast(factory); baseKeys.insertLast(baseKey);
		return true;
	}

	bool Pane(ToolTip@ before, ToolTip@ after, Item::Item@ item, const string &in desc, bool baselineFits)
	{
		if (before is null || after is null || before.m_blocks is null || after.m_blocks is null) return false;
		uint n = before.m_blocks.m_blocks.length();
		if (after.m_blocks.m_blocks.length() < n || after.m_insightItem !is item) return false;
		for (uint i = 0; i < n; i++)
		{
			auto a = cast<ScalableBlocks::TextBlock>(before.m_blocks.m_blocks[i]);
			auto b = cast<ScalableBlocks::TextBlock>(after.m_blocks.m_blocks[i]);
			if ((a is null) != (b is null) || (a !is null && b.m_sText.findFirst(a.m_sText) != 0)) return false;
		}
		vec2 size = after.GetSize();
		if (size.x != size.x || size.y != size.y || size.x < 0 || size.y < 0 || size.x > 100000 || size.y > 100000) return false;
		if (desc.isEmpty()) return true;
		if (!baselineFits || after.m_blocks.m_blocks.length() <= n) return false;
		for (uint i = n; i < after.m_blocks.m_blocks.length(); i++)
		{
			auto block = cast<ScalableBlocks::TextBlock>(after.m_blocks.m_blocks[i]);
			if (block !is null && (block.m_sText == desc || (!HWP::ItemInsights::g_detailsHint.isEmpty() && block.m_sText == HWP::ItemInsights::g_detailsHint))) return true;
		}
		return false;
	}

	void Check(uint i)
	{
		auto item = items[i];
		string mods = "[";
		auto generated = cast<Equipment::Item>(item);
		if (generated !is null)
			for (uint j = 0; j < generated.mods.length(); j++)
				mods += (j == 0 ? "" : ",") + GameLabImpactCoverage::Quote(generated.mods[j].m_id);
		mods += "]";
		string metadata = ",\"quality\":" + int(item.GetQuality()) + ",\"ilvl\":" + (generated is null ? -1 : generated.GetItemLevel(true)) + ",\"modifiers\":" + mods + ",\"setup_origin\":" + GameLabImpactCoverage::Quote(origins[i]) + ",\"factory_source\":" + GameLabImpactCoverage::Quote(factorySources[i]);
		if (generated !is null && !baseKeys[i].isEmpty())
		{
			AffixShape shape(generated, affixesEnabled);
			metadata += ",\"native_valid\":" + (generated.IsValid() ? "true" : "false") + ",\"hwp_affix_shape_valid\":" + (shape.valid ? "true" : "false")
				+ ",\"stat_tier\":" + shape.stat + ",\"rare_tier\":" + shape.rare + ",\"epic_tier\":" + shape.epic + ",\"skill_mods\":" + shape.skills;
		}
		else metadata += ",\"native_valid\":null,\"hwp_affix_shape_valid\":null,\"stat_tier\":null,\"rare_tier\":null,\"epic_tier\":null,\"skill_mods\":null";
		if (!baseKeys[i].isEmpty())
		{
			variantsChecked++;
			if (!checkedBases.exists(baseKeys[i])) { checkedBases.set(baseKeys[i], true); baseChecked++; }
		}
		if (item.GetSkill() is null && item.GetSecondarySkill() !is null)
		{
			failures++;
			print("[impactitems] {\"event\":\"fail\",\"id\":" + GameLabImpactCoverage::Quote(ids[i]) + metadata + ",\"reason\":\"secondary skill without primary\"}");
			return;
		}
		array<SValue@> fetch = player.m_currSkillData;
		array<Equipment::Equipment@> equipment = record.equipped.m_items;
		array<Skills::Skill@> skills = player.m_skills;
		array<int64> counters;
		for (uint j = 0; j < skills.length(); j++) counters.insertLast(record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[j].m_skillId)));
		float hp = record.hp, mana = record.mana;
		int attack = record.currStats.AttackPower, spell = record.currStats.SpellPower;
		ITooltip@ latest = HWP::ItemInsights::g_latest;
		auto params = Item::GetTooltipStyle(item.GetQuality());
		if (params is null) { failures++; print("[impactitems] {\"event\":\"fail\",\"id\":" + GameLabImpactCoverage::Quote(ids[i]) + metadata + ",\"reason\":\"style absent\"}"); return; }
		HWP::ItemInsights::Set(null);
		auto baseline = CreateItemTooltip(params, item, 0, 1, true);
		HWP::ItemInsights::Set(provider);
		auto actual = CreateItemTooltip(params, item, 0, 1, true);
		string description = provider.Describe(item, record);
		bool baselineFits = baseline !is null && HWP::ItemInsights::Fits(baseline);
		bool ok = Pane(baseline, actual, item, description, baselineFits);
		bool comparisonFits = true;
		string text = GameLabImpactTips::TooltipText(actual);
		uint blocks = actual is null || actual.m_blocks is null ? 0 : actual.m_blocks.m_blocks.length();
		HWP::ItemInsights::Decorate(actual, item);
		ok = ok && actual !is null && actual.m_blocks !is null && text == GameLabImpactTips::TooltipText(actual) && blocks == actual.m_blocks.m_blocks.length();
		string comparison = "not-equipment";
		auto eq = cast<Equipment::Equipment>(item);
		if (eq !is null)
		{
			Equipment::Equipment@ match;
			for (uint j = 0; j < equipment.length(); j++)
				if (equipment[j] !is null && equipment[j].GetSlot() == eq.GetSlot()) { @match = equipment[j]; break; }
			if (match is null) { @match = eq; selfComparisons++; comparison = "synthetic-self"; }
			else comparison = "equipped-same-slot";
			auto matchParams = Item::GetTooltipStyle(match.GetQuality());
			if (matchParams is null) ok = false;
			else
			{
				HWP::ItemInsights::Set(null);
				auto baseCompare = CreateCompareItemTooltip(params, matchParams, null, item, match, null, 0, match.GetPrice(), 0);
				HWP::ItemInsights::Set(provider);
				auto actualCompare = CreateCompareItemTooltip(params, matchParams, null, item, match, null, 0, match.GetPrice(), 0);
				bool fits = baseCompare !is null && HWP::ItemInsights::Fits(baseCompare, 0, HWP::ItemInsights::ComparisonWidth(baseCompare));
				comparisonFits = fits;
				if (baseCompare is null || actualCompare is null) ok = false;
				else
				{
					ok = ok && Pane(baseCompare.m_tooltipHover, actualCompare.m_tooltipHover, item, description, fits)
						&& Pane(baseCompare.m_tooltipMain, actualCompare.m_tooltipMain, match, provider.Describe(match, record), fits);
					string hover = GameLabImpactTips::TooltipText(actualCompare.m_tooltipHover);
					string main = GameLabImpactTips::TooltipText(actualCompare.m_tooltipMain);
					HWP::ItemInsights::DecorateComparison(actualCompare, item, match, null);
					ok = ok && hover == GameLabImpactTips::TooltipText(actualCompare.m_tooltipHover) && main == GameLabImpactTips::TooltipText(actualCompare.m_tooltipMain);
				}
				if (baseCompare !is null) baseCompare.Cleanup();
				if (actualCompare !is null) actualCompare.Cleanup();
				comparisons++;
			}
		}
		if (baseline !is null) baseline.Cleanup();
		if (actual !is null) actual.Cleanup();
		@HWP::ItemInsights::g_latest = latest;
		ok = ok && hp == float(record.hp) && mana == float(record.mana) && attack == record.currStats.AttackPower && spell == record.currStats.SpellPower
			&& fetch.length() == player.m_currSkillData.length() && equipment.length() == record.equipped.m_items.length() && skills.length() == player.m_skills.length();
		for (uint j = 0; j < fetch.length() && j < player.m_currSkillData.length(); j++) ok = ok && fetch[j] is player.m_currSkillData[j];
		for (uint j = 0; j < equipment.length() && j < record.equipped.m_items.length(); j++) ok = ok && equipment[j] is record.equipped.m_items[j];
		for (uint j = 0; j < skills.length() && j < player.m_skills.length(); j++) ok = ok && skills[j] is player.m_skills[j] && counters[j] == record.statsRun.GetStatCurr(HashString("damage-dealt-" + skills[j].m_skillId));
		if (!ok) failures++;
		print("[impactitems] {\"event\":\"item\",\"id\":" + GameLabImpactCoverage::Quote(ids[i]) + metadata + ",\"comparison\":" + GameLabImpactCoverage::Quote(comparison) + ",\"baseline_fits\":" + (baselineFits ? "true" : "false") + ",\"comparison_baseline_fits\":" + (comparisonFits ? "true" : "false") + ",\"pass\":" + (ok ? "true" : "false") + "}");
	}

	string NonDropFactory(const string &in id)
	{
		array<string> strains = {"lucky_leaf", "ember_kush", "saints_sage", "lightning_kush"};
		for (uint s = 0; s < strains.length(); s++)
			for (int n = 1; n <= 5; n++)
				if (id == "hwp_joint_" + strains[s] + "_" + n || id == "hwp_joint_mh_" + strains[s] + "_" + n)
					return "mods/farming/scripts/HWP/Farming/Joint.as:MakeJointById";
		array<string> fish = {"hwp_fish_perch", "hwp_fish_carp", "hwp_fish_trout", "hwp_fish_pike", "hwp_fish_salmon", "hwp_fish_sturgeon", "hwp_fish_golden_carp", "hwp_fish_abyssal_eel"};
		for (uint i = 0; i < fish.length(); i++)
			if (id == fish[i]) return "mods/fishing/scripts/HWP/Fishing/FishingModule.as:MakeFishItem";
		return "";
	}

	Item::Quality NonDropQuality(const string &in id)
	{
		if (id == "hwp_fish_salmon" || id == "hwp_fish_sturgeon") return Item::Quality::Uncommon;
		if (id == "hwp_fish_golden_carp" || id == "hwp_fish_abyssal_eel") return Item::Quality::Rare;
		return Item::Quality::Common;
	}

	Equipment::Item@ MakeNonDrop(Equipment::BaseItem@ base, Equipment::Generator@ generator, Item::Quality quality, int level)
	{
		Equipment::Item item;
		item.quality = quality;
		@item.baseItem = base;
		generator.GenerateItemMods(item, level, null);
		item.Finalize(randf(), level, 0, null, null);
		return item;
	}

	void Inapplicable(Equipment::BaseItem@ base, Item::Quality quality, const string &in reason)
	{
		print("[impactitems] {\"event\":\"quality_not_applicable\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id) + ",\"quality\":" + int(quality) + ",\"reason\":" + GameLabImpactCoverage::Quote(reason) + "}");
	}

	void ModifierDiagnostics(Equipment::Generator@ generator, Equipment::BaseItem@ base, Equipment::Item@ item, int level)
	{
		string ids = "[";
		for (uint i = 0; i < item.mods.length(); i++)
			ids += (i == 0 ? "" : ",") + GameLabImpactCoverage::Quote(item.mods[i] is null ? "<null>" : item.mods[i].m_id);
		ids += "]";
		for (uint i = 0; i < item.mods.length(); i++) if (item.mods[i] is null) { print("[impactitems] {\"event\":\"modifier_diagnostics\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id) + ",\"modifier_ids\":" + ids + ",\"reason\":\"null modifier, pool not inspected\"}"); return; }
		auto common = generator.GetAllPossibleItemModifiers(base, Item::Quality::Common, level, item.mods);
		auto uncommon = generator.GetAllPossibleItemModifiers(base, Item::Quality::Uncommon, level, item.mods);
		auto rare = generator.GetAllPossibleItemModifiers(base, Item::Quality::Rare, level, item.mods);
		auto epic = generator.GetAllPossibleItemModifiers(base, Item::Quality::Epic, level, item.mods);
		print("[impactitems] {\"event\":\"modifier_diagnostics\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id)
			+ ",\"quality\":" + int(item.quality) + ",\"ilvl\":" + level + ",\"actual_count\":" + item.mods.length()
			+ ",\"vanilla_required_count\":" + Equipment::EquipmentModifiersPerQuality(item.quality) + ",\"modifier_ids\":" + ids
			+ ",\"remaining_pool_common_uncommon_rare_epic\":[" + common.length() + "," + uncommon.length() + "," + rare.length() + "," + epic.length() + "]}");
	}

	class AffixShape
	{
		int stat, rare, epic, skills;
		bool valid;
		AffixShape(Equipment::Item@ item, bool enabled)
		{
			if (item is null || item.baseItem is null) return;
			bool clean = true;
			int required = Equipment::EquipmentModifiersPerQuality(item.quality);
			for (uint i = 0; i < item.mods.length(); i++)
			{
				auto mod = item.mods[i];
				if (mod is null) { clean = false; continue; }
				if (mod.m_id.isEmpty()) clean = false;
				if (mod.quality == Item::Quality::Common || mod.quality == Item::Quality::Uncommon) stat++;
				else if (mod.quality == Item::Quality::Rare) rare++;
				else if (mod.quality == Item::Quality::Epic) epic++;
				else clean = false;
				if (i == 0 && mod.quality != Item::Quality::Common && mod.quality != Item::Quality::Uncommon) clean = false;
				if (i == 1 && mod.quality != Item::Quality::Rare) clean = false;
				if (i == 2 && item.quality == Item::Quality::Epic && mod.quality != Item::Quality::Epic) clean = false;
				if (int(i) >= required && mod.quality != Item::Quality::Rare && mod.quality != Item::Quality::Epic) clean = false;
				if (int(i) > required && mod.quality == Item::Quality::Rare) clean = false;
				if (mod.skill !is null)
				{
					if (item.baseItem.skill !is null || (int(i) >= required && skills > 0)) clean = false;
					skills++;
				}
				for (uint j = 0; j < i; j++)
				{
					auto other = item.mods[j];
					if (other !is null && (mod.m_id == other.m_id || (mod.exclusive != 0 && mod.exclusive == other.exclusive))) clean = false;
				}
			}
			bool tiers = stat == 1 && rare >= 1 && rare <= 2 && (item.quality == Item::Quality::Rare ? epic == 0 : epic >= 1 && epic <= 2);
			int extras = int(item.mods.length()) - required;
			valid = enabled && clean && (item.quality == Item::Quality::Rare || item.quality == Item::Quality::Epic)
				&& tiers && stat + rare + epic == int(item.mods.length()) && extras >= 1
				&& extras <= (item.quality == Item::Quality::Rare ? 1 : 2);
		}
	}

	bool AffixesActive()
	{
		auto gm = cast<AGameplayGameMode>(g_gameMode);
		if (gm is null) return false;
		for (uint i = 0; i < gm.m_modules.length(); i++)
			if (gm.m_modules[i] !is null && gm.m_modules[i].m_id == "hwp-affixes")
				return HWP::Settings::GetBool("affixes.enabled", true) && HWP::Settings::GetInt("affixes.chance", 25) > 0;
		return false;
	}

	void GenerateBaseItems()
	{
		array<Item::Quality> qualities = {Item::Quality::Common, Item::Quality::Uncommon, Item::Quality::Rare, Item::Quality::Epic};
		Equipment::Generator generator;
		for (uint i = 0; i < Equipment::BaseItem::Instances.length(); i++)
		{
			auto base = Equipment::BaseItem::Instances[i];
			if (base is null) { truncated = true; return; }
			if (items.length() >= LIMIT) { truncated = true; return; }
			bool made = false;
			string reason = "no eligible quality";
			string factory = NonDropFactory(base.m_id);
			for (uint q = 0; q < qualities.length(); q++)
			{
				if (!factory.isEmpty() && qualities[q] != NonDropQuality(base.m_id)) { Inapplicable(base, qualities[q], "non-drop factory canonical quality only"); continue; }
				if (base.quality > qualities[q]) { Inapplicable(base, qualities[q], "below authored base quality"); continue; }
				int level = max(1, base.ilvl);
				if (qualities[q] == Item::Quality::Rare) level = max(10, level);
				if (qualities[q] == Item::Quality::Epic) level = max(level, min(20, base.ilvlMax));
				if (level > base.ilvlMax) { reason = "level exceeds maximum"; Inapplicable(base, qualities[q], reason); continue; }
				bool verified = generator.VerifyItem(base, qualities[q]);
				bool nonDrop = !verified && !factory.isEmpty() && !CheckGlobalConditionals(base.m_conditionals)
					&& qualities[q] == base.quality && qualities[q] == NonDropQuality(base.m_id);
				if (!verified && !nonDrop)
				{
					reason = !CheckGlobalConditionals(base.m_conditionals) ? "VerifyItem global conditional rejected" : "VerifyItem epic skill guard rejected";
					Inapplicable(base, qualities[q], reason);
					continue;
				}
				generator.m_qualities = qualities[q];
				generator.m_ilvl = level;
				Equipment::Item@ rolled;
				if (nonDrop) @rolled = MakeNonDrop(base, generator, qualities[q], level);
				else @rolled = generator.GenerateItem(base);
				string error;
				if (rolled is null) error = "GenerateItem returned null";
				else if (rolled.baseItem !is base) error = "generated base mismatch";
				else if (rolled.quality != qualities[q]) error = "generated quality mismatch";
				else
				{
					bool nativeValid = rolled.IsValid();
					AffixShape shape(rolled, affixesEnabled);
					print("[impactitems] {\"event\":\"generated_shape\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id) + ",\"quality\":" + int(rolled.quality)
						+ ",\"native_valid\":" + (nativeValid ? "true" : "false") + ",\"hwp_affix_shape_valid\":" + (shape.valid ? "true" : "false")
						+ ",\"actual_count\":" + rolled.mods.length() + ",\"vanilla_required_count\":" + Equipment::EquipmentModifiersPerQuality(rolled.quality)
						+ ",\"stat_tier\":" + shape.stat + ",\"rare_tier\":" + shape.rare + ",\"epic_tier\":" + shape.epic + ",\"skill_mods\":" + shape.skills + "}");
					if (!nativeValid && !shape.valid) { error = "generated modifier count or HWP shape invalid"; ModifierDiagnostics(generator, base, rolled, level); }
					else if (!Add(rolled, "base:" + base.m_id + "/q" + int(qualities[q]), nonDrop ? "sanctioned-nondrop" : "native-generator", nonDrop ? factory : "", base.m_id)) error = "duplicate or truncated variant";
					else if (!nativeValid) { affixOverrides++; affixExtras += rolled.mods.length() - Equipment::EquipmentModifiersPerQuality(rolled.quality); }
				}
				if (!error.isEmpty())
				{
					failures++; reason = error;
					print("[impactitems] {\"event\":\"setup_variant_fail\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id) + ",\"quality\":" + int(qualities[q]) + ",\"ilvl\":" + level + ",\"reason\":" + GameLabImpactCoverage::Quote(error) + "}");
					continue;
				}
				variantsGenerated++; qualityCounts[q]++; made = true;
			}
			if (made) baseGenerated++;
			if (!made)
			{
				baseFailed++; failures++;
				print("[impactitems] {\"event\":\"setup_fail\",\"id\":" + GameLabImpactCoverage::Quote("base:" + base.m_id) + ",\"base_quality\":" + int(base.quality) + ",\"ilvl\":" + base.ilvl + ",\"ilvl_max\":" + base.ilvlMax + ",\"reason\":" + GameLabImpactCoverage::Quote(reason) + "}");
			}
		}
	}

	void Run(array<string>@ args)
	{
		if (active) { HWP::Commands::Reply("impactitems FAIL: already active"); return; }
		@record = GetLocalPlayerRecord();
		@player = record is null ? null : cast<PlayerBase>(record.actor);
		@provider = HWP::ItemInsights::g_provider;
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (player is null || record.equipped is null || provider is null || !provider.Enabled() || gm is null) { HWP::Commands::Reply("impactitems FAIL: player or provider absent"); return; }
		items.resize(0); ids.resize(0); origins.resize(0); factorySources.resize(0); baseKeys.resize(0); checkedBases.deleteAll(); truncated = false;
		failures = 0; tooltipFailures = 0; baseGenerated = 0; baseChecked = 0; baseFailed = 0; variantsGenerated = 0; variantsChecked = 0; affixOverrides = 0; affixExtras = 0;
		affixesEnabled = AffixesActive();
		for (uint i = 0; i < qualityCounts.length(); i++) qualityCounts[i] = 0;
		for (uint i = 0; i < Equipment::UniqueEquipment::Instances.length(); i++) { auto x = Equipment::UniqueEquipment::Instances[i]; if (x is null) truncated = true; else Add(x, "unique:" + x.m_id); }
		for (uint i = 0; i < Item::SimpleItem::Instances.length(); i++) { auto x = Item::SimpleItem::Instances[i]; if (x is null) truncated = true; else Add(x, "simple:" + x.m_id); }
		for (uint i = 0; i < Item::Trinket::Instances.length(); i++) { auto x = Item::Trinket::Instances[i]; if (x is null) truncated = true; else Add(x, "trinket:" + x.m_id); }
		for (uint i = 0; i < Item::Valuable::Instances.length(); i++) { auto x = Item::Valuable::Instances[i]; if (x is null) truncated = true; else Add(x, "valuable:" + x.m_id); }
		for (uint i = 0; i < record.equipped.m_items.length(); i++) if (record.equipped.m_items[i] !is null) Add(record.equipped.m_items[i], "equipped:" + record.equipped.m_items[i].GetIDHash());
		GenerateBaseItems();
		if (truncated || items.isEmpty()) { HWP::Commands::Reply("impactitems FAIL: truncated or empty inventory"); return; }
		index = 0; comparisons = 0; selfComparisons = 0; active = true;
		print("[impactitems] {\"event\":\"begin\",\"items\":" + items.length() + ",\"base_definitions\":" + Equipment::BaseItem::Instances.length() + ",\"base_generated\":" + baseGenerated + ",\"base_quality_variants_generated\":" + variantsGenerated + ",\"base_setup_failed\":" + baseFailed + ",\"qualities_common_uncommon_rare_epic\":[" + qualityCounts[0] + "," + qualityCounts[1] + "," + qualityCounts[2] + "," + qualityCounts[3] + "],\"setup\":\"RNG before preview; one rolled variant per eligible quality, not all affix combinations; epic target level 20 if allowed\"}");
		generation++;
		gm.m_widgetScriptHosts.insertLast(GameLabImpactItemSweepHost(generation));
		HWP::Commands::Reply("impactitems READY: bounded sweep started");
	}

	void Update()
	{
		if (!active) return;
		if (GetLocalPlayerRecord() !is record || record.actor !is player || HWP::ItemInsights::g_provider !is provider) { active = false; print("[impactitems] {\"event\":\"aborted\"}"); return; }
		for (uint n = 0; n < PER_FRAME && index < items.length(); n++, index++)
		{
			uint before = failures;
			Check(index);
			tooltipFailures += failures - before;
		}
		if (index < items.length()) return;
		active = false;
		print("[impactitems] {\"event\":\"end\",\"items\":" + items.length() + ",\"done\":" + index + ",\"failures\":" + failures + ",\"tooltip_failures\":" + tooltipFailures + ",\"comparisons\":" + comparisons + ",\"synthetic_self\":" + selfComparisons + ",\"base_definitions\":" + Equipment::BaseItem::Instances.length() + ",\"base_generated\":" + baseGenerated + ",\"base_checked\":" + baseChecked + ",\"base_quality_variants_generated\":" + variantsGenerated + ",\"base_quality_variants_checked\":" + variantsChecked + ",\"base_setup_failed\":" + baseFailed + ",\"hwp_affix_overrides\":" + affixOverrides + ",\"hwp_affix_extras\":" + affixExtras + ",\"truncated\":false,\"partition_pass\":" + (failures == 0 && baseGenerated == Equipment::BaseItem::Instances.length() && baseChecked == baseGenerated && variantsChecked == variantsGenerated ? "true" : "false") + "}");
	}
	void Init() { HWP::Commands::Register("impactitems", ": bounded loaded item tooltip sweep", HWP::Commands::Handler(GameLabImpactItemSweep::Run)); }
}

class GameLabImpactItemSweepHost : ScriptWidgetHost
{
	uint m_generation;
	GameLabImpactItemSweepHost(uint generation) { m_generation = generation; }
	void Update(int dt) override { if (m_generation == GameLabImpactItemSweep::generation) GameLabImpactItemSweep::Update(); }
	void Draw(SpriteBatch& batch, int idt) override {}
	bool ShouldSaveExistance() override { return false; }
	void Stop() override {}
}
