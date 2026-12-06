interface ITooltip
{
	vec2 GetSize();
	void Draw(SpriteBatch &sb, vec2 pos);
	array<string>@ GetShownIcons();
	void Cleanup();
}

class ToolTip : ITooltip
{
	ScriptSprite@ m_topLeft;
	ScriptSprite@ m_topMid;
	ScriptSprite@ m_topRight;

	ScriptSprite@ m_fillLeft;
	ScriptSprite@ m_fillMid;
	ScriptSprite@ m_fillRight;

	ScriptSprite@ m_botLeft;
	ScriptSprite@ m_botMid;
	ScriptSprite@ m_botRight;

	ScalableBlocksContainer@ m_blocks;
	array<string>@ m_icons;

	int m_width;
	int m_height;

	BitmapString@ m_headerText;
	Item::Item@ m_insightItem;



	ToolTip(SValue@ params)
	{
		UnitPtr u;
		Texture2D@ tex = Resources::GetTexture2D("gui/panels.png");

		@m_topLeft = ScriptSprite(GetParamArray(u, params, "top-left"));
		@m_topMid = ScriptSprite(GetParamArray(u, params, "top"));
		@m_topRight = ScriptSprite(GetParamArray(u, params, "top-right"));

		@m_fillLeft = ScriptSprite(GetParamArray(u, params, "top-left-filler"));
		@m_fillMid = ScriptSprite(GetParamArray(u, params, "top-middle-filler"));
		@m_fillRight = ScriptSprite(GetParamArray(u, params, "top-right-filler"));

		@m_botLeft = ScriptSprite(GetParamArray(u, params, "bottom-left"));
		@m_botMid = ScriptSprite(GetParamArray(u, params, "bottom"));
		@m_botRight = ScriptSprite(GetParamArray(u, params, "bottom-right"));

		@m_blocks = ScalableBlocksContainer();
	}

	array<string>@ GetShownIcons() { return m_icons; }

	void Initialize(array<ScalableBlocks::Block@>@ blocks, array<string>@ icons, int width, bool allowResize = true)
	{
		vec2 size = m_blocks.Initialize(blocks, width, allowResize);
		m_width = int(size.x);
		m_height = int(size.y);
		@m_icons = icons;
		if (m_icons !is null && m_icons.length() <= 0)
			@m_icons = null;
	}

	void Initialize(array<ScalableBlocks::Block@>@ blocks, int width, bool allowResize = true)
	{
		vec2 size = m_blocks.Initialize(blocks, width, allowResize);
		m_width = int(size.x);
		m_height = int(size.y);
		@m_icons = null;
	}

	void Cleanup()
	{
		m_blocks.Cleanup();
		if (m_headerText !is null)
			m_headerText.Cleanup();
	}

	vec2 GetSize()
	{
		return vec2(m_width, m_height);
	}

	void Draw(SpriteBatch& sb, vec2 pos)
	{
		vec2 contentPos = pos;
		for (uint i = 0; i < m_blocks.m_blocks.length(); i++)
		{
			auto block = m_blocks.m_blocks[i];

			if (i == 0)
			{
				m_topLeft.Draw(sb, pos, g_menuTime);

				m_topMid.Draw(sb, vec4(
					pos.x + m_topLeft.GetWidth(),
					pos.y,
					m_width - m_topLeft.GetWidth() - m_topRight.GetWidth(),
					m_topMid.GetHeight()), g_menuTime);

				m_topRight.Draw(sb, pos + vec2(m_width - m_topRight.GetWidth(), 0), g_menuTime);

				if (block.m_size.y > m_topMid.GetHeight())
				{
					m_fillLeft.Draw(sb, vec4(
						pos.x,
						pos.y + m_topLeft.GetHeight(),
						m_fillLeft.GetWidth(),
						block.m_size.y - m_topLeft.GetHeight()), g_menuTime);
					
					m_fillMid.Draw(sb, vec4(
						pos.x + m_fillLeft.GetWidth(),
						pos.y + m_topMid.GetHeight(),
						m_width - m_fillLeft.GetWidth() - m_fillRight.GetWidth(),
						block.m_size.y - m_topMid.GetHeight()), g_menuTime);
					
					m_fillRight.Draw(sb, vec4(
						pos.x + m_width - m_fillRight.GetWidth(),
						pos.y + m_topRight.GetHeight(),
						m_fillRight.GetWidth(),
						block.m_size.y - m_topRight.GetHeight()), g_menuTime);
				}

				if (m_blocks.m_separatorRight !is null)
					contentPos.y += m_blocks.m_separatorRight.GetHeight();

				if (i == m_blocks.m_blocks.length() - 1)
				{
					m_botLeft.Draw(sb, vec2(contentPos.x, contentPos.y + block.m_size.y), g_menuTime);

					m_botMid.Draw(sb, vec4(
						contentPos.x + m_botLeft.GetWidth(),
						contentPos.y + block.m_size.y,
						m_width - m_botLeft.GetWidth() - m_botRight.GetWidth(),
						m_botMid.GetHeight()), g_menuTime);

					m_botRight.Draw(sb, vec2(contentPos.x + m_width - m_botRight.GetWidth(), contentPos.y + block.m_size.y), g_menuTime);
				}
				else
					contentPos.y += block.m_size.y;

				continue;
			}
			else if (i == m_blocks.m_blocks.length() - 1)
			{
				if (block.m_size.y > m_botLeft.GetHeight())
				{
					m_fillLeft.Draw(sb, vec4(
						contentPos.x,
						contentPos.y,
						m_fillLeft.GetWidth(),
						block.m_size.y - m_botLeft.GetHeight()), g_menuTime);

					m_fillMid.Draw(sb, vec4(
						contentPos.x + m_fillLeft.GetWidth(),
						contentPos.y,
						m_width - m_fillRight.GetWidth() - m_fillLeft.GetWidth(),
						block.m_size.y - m_botMid.GetHeight()), g_menuTime);

					m_fillRight.Draw(sb, vec4(
						contentPos.x + m_width - m_fillRight.GetWidth(),
						contentPos.y,
						m_fillRight.GetWidth(),
						block.m_size.y - m_botRight.GetHeight()), g_menuTime);
				}

				m_botLeft.Draw(sb, vec2(contentPos.x, contentPos.y + block.m_size.y - m_botLeft.GetHeight()), g_menuTime);

				m_botMid.Draw(sb, vec4(
					contentPos.x + m_botLeft.GetWidth(),
					contentPos.y + block.m_size.y - m_botMid.GetHeight(),
					m_width - m_botLeft.GetWidth() - m_botRight.GetWidth(),
					m_botMid.GetHeight()), g_menuTime);

				m_botRight.Draw(sb, vec2(contentPos.x + m_width - m_botRight.GetWidth(), contentPos.y + block.m_size.y - m_botRight.GetHeight()), g_menuTime);
			}
			else
			{
				m_fillLeft.Draw(sb, vec4(
					contentPos.x,
					contentPos.y,
					m_fillLeft.GetWidth(),
					block.m_size.y), g_menuTime);

				m_fillMid.Draw(sb, vec4(
					contentPos.x + m_fillLeft.GetWidth(),
					contentPos.y,
					m_width - m_fillLeft.GetWidth() - m_fillRight.GetWidth(),
					block.m_size.y), g_menuTime);

				m_fillRight.Draw(sb, vec4(
					contentPos.x + m_width - m_fillRight.GetWidth(),
					contentPos.y,
					m_fillRight.GetWidth(),
					block.m_size.y), g_menuTime);
			}

			contentPos.y += block.m_size.y;
		}

		m_blocks.Draw(sb, pos);

		if (m_headerText !is null)
			sb.DrawString(pos + vec2((m_width - m_headerText.GetWidth()) / 2, -7), m_headerText);
	}
}

class CharacterPickTooltip : ToolTip
{
	vec4 m_backgroundColor;

	CharacterPickTooltip(SValue@ params)
	{
		super(params);

		m_backgroundColor = ParseColorRGBA("#473c2e");
	}

	void Initialize(array<ScalableBlocks::Block@>@ blocks, int width, bool allowResize = true) override
	{
		ToolTip::Initialize(blocks, width, allowResize);
	}

	void Draw(SpriteBatch& sb, vec2 pos) override
	{
		vec4 rect = vec4(pos.x + 2, pos.y + 2, m_width - 4, m_height - 4);
		sb.FillRectangle(rect, m_backgroundColor);

		ToolTip::Draw(sb, pos);
	}
}

Sprite@ GetQualitySprite(Item::Quality quality)
{
	auto def = Resources::GetGUIDef("gui/playermenu/character.gui");
	Sprite@ ret;

	switch (quality)
	{
		case Item::Quality::None:
		case Item::Quality::Common:
			@ret = def.GetSprite("item-background-common");
			break;

		case Item::Quality::Uncommon:
			@ret = def.GetSprite("item-background-uncommon");
			break;

		case Item::Quality::Rare:
			@ret = def.GetSprite("item-background-rare");
			break;

		case Item::Quality::Epic:
			@ret = def.GetSprite("item-background-epic");
			break;

		case Item::Quality::Legendary:
			@ret = def.GetSprite("item-background-legendary");
			break;

		case Item::Quality::Unique:
			@ret = def.GetSprite("item-background-unique");
			break;

		case Item::Quality::Quest:
			@ret = def.GetSprite("item-background-quest");
			break;

		case Item::Quality::Cursed:
			@ret = def.GetSprite("item-background-cursed");
			break;

		default:
			PrintError("No QualitySprite for " + Item::QualityToString(quality) + " quality.");
			return null;
	}

	return ret;
}

ScriptSprite@ CreateScriptSprite(array<SValue@>@ params)
{
	if (params is null)
		return null;

	return ScriptSprite(params);
}

ToolTip@ CreateTooltip(SValue@ params, const string &in title, const string &in text, Item::Quality quality = Item::Quality::None, const string &in headerText = "")
{
	array<ScalableBlocks::Block@> blocks;
	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	// Title
	if (quality == Item::Quality::None)
		blocks.insertLast(ScalableBlocks::TextBlock(title, col, vec2(0, 0), offset, padding));
	else
		blocks.insertLast(ScalableBlocks::TextBlock("\\c" + Item::QualityColorString(quality) + title, col, vec2(0, 0), offset, padding));

	if(!text.isEmpty())
		blocks.insertLast(ScalableBlocks::TextBlock(text, col, vec2(0, 0), offset, padding));

	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(params);
	tt.Initialize(blocks, 113);

	if (!headerText.isEmpty())
		@tt.m_headerText = Resources::GetBitmapFont("gui/fonts/lookout7_2.fnt").BuildText(headerText, -1, TextAlignment::Center, vec4(1.0f, 0.65f, 0.05f, 1.0f));

	return tt;
}

ToolTip@ CreateTitledTooltip(SValue@ params, const string &in title, const string &in text, ScriptSprite@ icon, ScriptSprite@ iconFrame, Item::Quality quality = Item::Quality::None, const string &in headerText = "")
{
	array<ScalableBlocks::Block@> blocks;
	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	int padTitleHeight = 8;
	if (icon is null)
		padTitleHeight = 4;

	// Title
	if (quality == Item::Quality::None)
	{
		blocks.insertLast(ScalableBlocks::TitleBlock(title, "", col, 
			icon, iconFrame, null, offset, padding + vec2(0, padTitleHeight), -11, TextAlignment::Center));
	}
	else
	{
		blocks.insertLast(ScalableBlocks::TitleBlock("\\c" + Item::QualityColorString(quality) + title, "", Item::QualityColor(quality), 
			icon, iconFrame, GetQualitySprite(quality), offset, padding + vec2(0, padTitleHeight), -11, TextAlignment::Center));
	}

	if(!text.isEmpty())
	{
		// Separator
		blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

		blocks.insertLast(ScalableBlocks::TextBlock(text, col, vec2(0, 0), offset, padding));
	}

	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(params);
	tt.Initialize(blocks, 113);

	if (!headerText.isEmpty())
		@tt.m_headerText = Resources::GetBitmapFont("gui/fonts/lookout7_2.fnt").BuildText(headerText, -1, TextAlignment::Center, vec4(1.0f, 0.65f, 0.05f, 1.0f));

	return tt;
}

ToolTip@ CreateItemTooltip(SValue@ params, Item::Item@ item, int price, int count = 1, bool active = false, bool decorate = true)
{
	if (item is null)
		return null;

	PlayerRecord@ record = GetLocalPlayerRecord();
	if (record is null)
		return null;

	// Trinkets
	auto trinketItem = cast<Item::Trinket>(item);
	if (trinketItem !is null)
	{
		auto tip = CreateTrinketTooltip(params, trinketItem, active ? Resources::GetString(".tooltip.header.active.trinket") : "");
		if (decorate) HWP::ItemInsights::Decorate(tip, item);
		return tip;
	}

	auto mapItem = cast<Item::MissionMap>(item);
	if (mapItem !is null)
	{
		auto tip = CreateMapTooltip(params, mapItem.m_def);
		if (decorate) HWP::ItemInsights::Decorate(tip, item);
		return tip;
	}

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);
	int tooltipWidth = 140;

	// Title
	blocks.insertLast(ScalableBlocks::TitleBlock("\\c" + Item::QualityColorString(item.GetQuality()) + item.GetName(), "", 
		Item::QualityColor(item.GetQuality()), 
		item.GetIcon(), iconFrame, GetQualitySprite(item.GetQuality()), offset, padding + vec2(0, 8), -11, TextAlignment::Center));


	// Equipment
	auto eqItem = cast<Equipment::Equipment>(item);
	if (eqItem !is null && eqItem.GetModifiers() !is null)
	{
		// Separator
		blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));
		
		PlayerStatsDetail stats;
		PlayerModifierCollection mods;
		mods.AddModifiers(eqItem.GetModifiers(), eqItem.GetModifierIntensity(), eqItem, true);
		mods.BuildStatsDetail(record, stats);

		// Requirements
		auto textArr = StatsText::GetRequirement(eqItem, record, icons);
		if (textArr.length() > 0)
		{
			string text = Resources::GetString(".tooltip.stats.required");
			for (uint i = 0; i < textArr.length(); i++)
				text += textArr[i] + (i == textArr.length() - 1 ? "" : "\n");

			blocks.insertLast(ScalableBlocks::TextBlock(text, col, vec2(0.5, 0), offset, padding + vec2(0, 2), 4));
		}

		// Hand Equipment
		bool isHandHeld = (eqItem.GetSlot() == Equipment::Slot::MainHand || eqItem.GetSlot() == Equipment::Slot::OffHand || eqItem.GetSlot() == Equipment::Slot::TwoHanded);
		if (isHandHeld)
		{
			string text = StatsText::GetDamage(stats, record, icons);
			if (!text.isEmpty())
				blocks.insertLast(ScalableBlocks::TextBlock(text, col, vec2(0.5f, 0), offset, padding, 2));
		}

		// Attributes
		auto attributes = StatsText::GetAttributes(stats, isHandHeld, icons);
		if (attributes.length() > 0)
		{
			string whitespace = "     ";
			for (uint i = 0; i < attributes.length(); i += 2)
			{
				if ((i + 1) < attributes.length())
					blocks.insertLast(ScalableBlocks::TextBlock(attributes[i] + whitespace + attributes[i + 1], col, vec2(0.5f, 0), offset, padding + vec2(0, 1)));
				else
					blocks.insertLast(ScalableBlocks::TextBlock(attributes[i], col, vec2(0.5f, 0), offset, padding + vec2(0, 1)));
			}
		}

		// Complex Modifiers
		auto complMods = StatsText::GetComplexModifiers(stats, icons);
		for (uint i = 0; i < complMods.length(); i++)
			blocks.insertLast(ScalableBlocks::TextBlock(Resources::GetString(complMods[i], g_tooltipColors), col, vec2(0.5f, 0), offset, padding));

		// Triggers
		string triggers = StatsText::GetTrigger(item);
		if (!triggers.isEmpty())
			blocks.insertLast(ScalableBlocks::TextBlock(Resources::GetString(triggers), col, vec2(0.5f, 0), offset, padding));

		for (uint i = 0; i < stats.IconsShown.length(); i++)
			icons.insertLast(stats.IconsShown[i]);

		// Item Skill
		{
			auto skill = item.GetSkill();
			if (skill !is null)
			{
				// Separator
				if (blocks.length() > 2)
					blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

				blocks.insertLast(ScalableBlocks::SkillBlock(
					Resources::GetString(skill.m_name, g_tooltipColors), 
					Resources::GetString(skill.m_description, g_tooltipColors),
					skill.m_tags, Tweak::ToolTip_SkillTextColor, 
					null, 
					iconFrame, offset, padding, 0, TextAlignment::Center));
			}

			auto skill2 = item.GetSecondarySkill();
			if (skill2 !is null)
			{
				blocks.insertLast(ScalableBlocks::SkillBlock(
					Resources::GetString(skill2.m_name, g_tooltipColors), 
					Resources::GetString(skill2.m_description, g_tooltipColors),
					skill.m_tags, Tweak::ToolTip_SkillTextColor, 
					null, 
					iconFrame, offset, padding, 0, TextAlignment::Center));
			}
		}

		// Slot
		string slotText = Equipment::SlotToTooltip(eqItem.GetSlot());
		if (!slotText.isEmpty())
			blocks.insertLast(ScalableBlocks::TextBlock(slotText, col, vec2(1, 0), offset, padding + vec2(0, 2), -1, TextAlignment::Right));

		// iLvl
		if (eqItem !is null && eqItem.GetItemLevel() > 0)
			blocks.insertLast(ScalableBlocks::TextBlock(Resources::GetString(".tooltip.equipment.ilvl", {{"ilvl", eqItem.GetItemLevelText()}}), col, vec2(1, 0), offset, padding, 0, TextAlignment::Right));

		// Price
		// string sPrice = StatsText::GetPrice(price, count);
		// if (!sPrice.isEmpty())
		// 	blocks.insertLast(ScalableBlocks::TextBlock(sPrice, col, offset, padding));
	}
	/*
	else if (cast<Item::MissionMap>(item) !is null)
	{
		auto mapItem = cast<Item::MissionMap>(item);
		blocks.insertLast(ScalableBlocks::TextBlock("\n" + item.GetDescription(record) + "\n", vec4(1,1,1,0), vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));
	}
	*/
	else
	{
		blocks.insertLast(ScalableBlocks::TextBlock("\n" + item.GetDescription(record) + "\n", vec4(1,1,1,0), vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));
	}



	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(params);
	tt.Initialize(blocks, icons, tooltipWidth);

	if (active)
	{
		string text = Resources::GetString(".tooltip.header.active.equipment");
		if (!text.isEmpty())
			@tt.m_headerText = Resources::GetBitmapFont("gui/fonts/lookout7_2.fnt").BuildText(text, -1, TextAlignment::Center, vec4(1.0f, 0.65f, 0.05f, 1.0f));
	}

	if (decorate) HWP::ItemInsights::Decorate(tt, item);
	return tt;
}


ToolTip@ CreateTrinketTooltip(SValue@ params, Item::Trinket@ trinketItem, string &in header, int overrideAttune = -1, bool blueprint = false)
{
	if (trinketItem is null)
		return null;

	PlayerRecord@ record = GetLocalPlayerRecord();
	if (record is null)
		return null;

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);
	int tooltipWidth = 140;

	// Title
	blocks.insertLast(ScalableBlocks::TitleBlock("\\c" + Item::QualityColorString(trinketItem.GetQuality()) + trinketItem.GetName(), "", 
		Item::QualityColor(trinketItem.GetQuality()), 
		trinketItem.GetIcon(), iconFrame, GetQualitySprite(trinketItem.GetQuality()), offset, padding + vec2(0, 8), -11, TextAlignment::Center));
	
	string desc;
	
	if (overrideAttune == 0)
		desc = trinketItem.m_desc1;
	else if (overrideAttune == 1)
		desc = trinketItem.m_desc2;
	else
		desc = trinketItem.GetDescription(record);
	
	blocks.insertLast(ScalableBlocks::TextBlock("\n" + desc + "\n", vec4(1,1,1,0), vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));
	
	if (trinketItem.m_descicons !is null)
	{
		for (uint i = 0; i < trinketItem.m_descicons.length(); i++)
			icons.insertLast(trinketItem.m_descicons[i]);
	}
	
	if (trinketItem.m_set !is null)
	{
		auto set = trinketItem.m_set;
		int setCount = 0;
		
		for (uint i = 0; i < record.trinketInventory.m_items.length(); i++)
		{
			if (set is record.trinketInventory.m_items[i].m_set)
				setCount++;
		}
		
		if (!blueprint)
		{
			blocks.insertLast(ScalableBlocks::TextBlock(set.m_name + " (" + setCount + "/" + set.m_totItems  + "):", Tweak::ToolTip_SetColor, vec2(0, 0), offset, padding));
			
			for (uint i = 0; i < set.m_bonuses.length(); i++)
			{
				auto bonus = set.m_bonuses[i];
				auto bonusColor = (setCount >= bonus.m_num) ? Tweak::ToolTip_SetAwardedTextColor : Tweak::ToolTip_SetNotAwardedTextColor;
				blocks.insertLast(ScalableBlocks::TextBlock("  " + bonus.m_num + ": " + bonus.m_desc, bonusColor, vec2(0, 0), offset, padding));
			}
			
			if (set.m_descicons !is null)
			{
				for (uint i = 0; i < set.m_descicons.length(); i++)
					icons.insertLast(set.m_descicons[i]);
			}
			
			tooltipWidth = 160;
		}
		else
			blocks.insertLast(ScalableBlocks::TextBlock(set.m_name, Tweak::ToolTip_SetColor, vec2(0, 0), offset, padding));
	}


	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(params);
	tt.Initialize(blocks, icons, tooltipWidth);

	if (!header.isEmpty())
		@tt.m_headerText = Resources::GetBitmapFont("gui/fonts/lookout7_2.fnt").BuildText(header, -1, TextAlignment::Center, vec4(1.0f, 0.65f, 0.05f, 1.0f));

	return tt;
}

ToolTip@ CreateMapTooltip(SValue@ params, Item::MissionMapDef@ map)
{
	if (map is null)
		return null;

	PlayerRecord@ record = GetLocalPlayerRecord();
	if (record is null)
		return null;

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);
	int tooltipWidth = 150;

	// Title
	blocks.insertLast(ScalableBlocks::TitleBlock("\\c" + Item::QualityColorString(map.m_quality) + map.m_mission.m_name, "", 
		Item::QualityColor(map.m_quality), 
		ScriptSprite(Resources::GetTexture2D("items/icons_special.png"), vec4(72, 0, 24, 24)), iconFrame, GetQualitySprite(map.m_quality), offset, padding + vec2(0, 8), -11, TextAlignment::Center));
	
	blocks.insertLast(ScalableBlocks::TextBlock("\n" + map.m_mission.m_description + "\n\n" +
	
	Resources::GetString(".item.info.tooltip.map.awards", {
		{ "slot", Resources::GetString(".item.info.tooltip.slot." + Equipment::SlotToString(map.m_slot)) }, 
		{ "quality", Resources::GetString(".item.quality." + Item::QualityToString(map.m_quality)) },
		{ "ilvl", map.m_level }
	})
	
	+ "\n", vec4(1,1,1,0), vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));
	
	blocks[blocks.length() - 1].m_heightAdd = 4;
	
	auto tt = ToolTip(params);
	tt.Initialize(blocks, icons, tooltipWidth);
	
	return tt;
}

ToolTip@ CreateSkillTooltip(SValue@ params, Skills::Skill@ skill)
{
	if (skill is null)
		return null;

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	auto cost = skill.GetCost();
	vec2 mul(1.0f);
	vec2 fCost = vec2(cost.flatCost.x, cost.flatCost.y);

	auto record = GetLocalPlayerRecord();
	if (record !is null)
	{
		auto player = GetLocalPlayer();
		if (player !is null)
			mul = record.GetModifiers().SkillCostMul(player);

		vec2 maxPts(float(record.MaxHealth()), float(record.MaxMana()));
		vec2 currPts = vec2(record.hp, record.mana) * maxPts;
		fCost += cost.percentageMaxCost * maxPts + cost.percentageCurrCost * currPts;
		fCost *= mul * cost.multiplier;
	}

	int healthCost = int(fCost.x);
	int manaCost = int(fCost.y);
	vec4 costColor = healthCost > 0 ? vec4(0.9623, 0, 0.0377, 1) : vec4(0, 0.43, 0.57, 1);

	// Title
	blocks.insertLast(ScalableBlocks::SkillTitleBlock(skill.m_name, "", vec4(1), 
		skill.m_icon, iconFrame, offset, padding + vec2(0, 8), -11, TextAlignment::Center, healthCost > 0 ? healthCost : manaCost, costColor));

	// Separator
	blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

	StringBuilder desc;
	
	Item::ItemSkillDef@ itemDef = Item::ItemSkillDef::Get(skill.m_skillId);
	PlayerSkillDef@ insightDef;
	if (itemDef !is null)
	{
		AppendTagsList(desc, itemDef.m_tags);
		desc.Append(Resources::GetString(itemDef.m_description));
		
		if (itemDef.m_descicons !is null)
		{
			for (uint i = 0; i < itemDef.m_descicons.length(); i++)
				icons.insertLast(itemDef.m_descicons[i]);
		}
	}
	else
	{
		PlayerSkillDef@ skillDef = null;
		if (record !is null && record.playerClass !is null)
			@skillDef = record.playerClass.GetSkillDef(skill.m_skillId);
		
		if (skillDef is null)
		{
			for (uint i = 0; i < PlayerClass::Instances.length(); i++)
			{
				auto plrClass = PlayerClass::Instances[i];
				for (uint j = 0; j < plrClass.m_skillDefs.length(); j++)
				{
					if (plrClass.m_skillDefs[j].m_id == skill.m_id)
					{
						@skillDef = plrClass.m_skillDefs[j];
						break;
					}
					
					if (skillDef !is null)
						break;
				}
			}
		}
		/*
		auto charCreateWindow = cast<CreateCharacterWindow>(cast<BaseGameMode>(g_gameMode).m_windowManager.GetCurrentWindow());
		if (skillDef is null && charCreateWindow !is null)
			@skillDef = PlayerClass::Get(charCreateWindow.m_classTab.m_currClass.m_idHash).GetSkillDef(skill.m_skillId);
		*/
		if (skillDef !is null)
		{
			@insightDef = skillDef;
			AppendTagsList(desc, skillDef.m_tags);
			AppendSkillDesc(record, desc, skillDef);
			desc.Append("\n"); 
			
			if (skillDef.m_descicons !is null)
			{
				for (uint i = 0; i < skillDef.m_descicons.length(); i++)
					icons.insertLast(skillDef.m_descicons[i]);
			}
		}
	}

	blocks.insertLast(ScalableBlocks::TextBlock(desc.String(), col, vec2(0, 0), offset, padding));
	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(Resources::GetSValue("gui/variable/itemtooltip_common.sval")); // ?
	tt.Initialize(blocks, icons, 140);
	if (itemDef !is null)
		HWP::SkillInsights::DecorateItemSkill(tt, skill, record);
	else if (insightDef !is null && record !is null && record.actor is skill.m_owner)
		HWP::SkillInsights::Decorate(tt, insightDef, record.GetSkillLevel(insightDef), record);

	return tt;
}

ToolTip@ CreateSkillTooltip(SValue@ params, Skills::Skill@ skill, int lvl, bool owned, bool buyable)
{
	if (skill is null)
		return null;

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	auto record = GetLocalPlayerRecord();

	// Title
	blocks.insertLast(ScalableBlocks::SkillTitleBlock(skill.m_name, 
		Resources::GetString(".menu.loadgame.charlevel", {{ "level", (lvl + 1) }}), vec4(1), 
		skill.m_icon, iconFrame, offset, padding + vec2(0, 8), -11, TextAlignment::Left, 0, vec4(0)));

	// Separator
	blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

	StringBuilder desc;
	
	Item::ItemSkillDef@ itemDef = Item::ItemSkillDef::Get(skill.m_skillId);
	PlayerSkillDef@ skillDef = record.playerClass.GetSkillDef(skill.m_skillId);
	
	if (itemDef !is null)
	{
		AppendTagsList(desc, itemDef.m_tags);
		desc.Append(Resources::GetString(itemDef.m_description));
		
		if (itemDef.m_descicons !is null)
		{
			for (uint i = 0; i < itemDef.m_descicons.length(); i++)
				icons.insertLast(itemDef.m_descicons[i]);
		}
	}
	else if (skillDef !is null)
	{
		AppendTagsList(desc, skillDef.m_tags);
		AppendSkillDesc(record, desc, skillDef, lvl + 1);
		
		desc.Append("\n");
		
		if (skillDef.m_descicons !is null)
		{
			for (uint i = 0; i < skillDef.m_descicons.length(); i++)
				icons.insertLast(skillDef.m_descicons[i]);
		}
	}

	blocks.insertLast(ScalableBlocks::TextBlock(desc.String(), col, vec2(0, 0), offset, padding));
	blocks[blocks.length() - 1].m_heightAdd = 4;

	if (buyable || !owned)
	{
		if (skillDef !is null)
		{
			string costText;
			if (!buyable)
				costText += "\\cff0000";

			costText += Resources::GetString(".menu.player.skills.upgrade", {{ "cost", skillDef.m_levelSkillCost[lvl] }});

			blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));
			blocks.insertLast(ScalableBlocks::TextBlock(costText, col, vec2(1, 0), offset + vec2(0, -1), padding + vec2(0, 1), 0, TextAlignment::Right));
		}
	}

	auto tt = ToolTip(Resources::GetSValue("gui/variable/itemtooltip_common.sval")); // ?
	tt.Initialize(blocks, icons, 140);
	if (itemDef is null)
		HWP::SkillInsights::Decorate(tt, skillDef, lvl + 1, record);
	else if (itemDef.m_librarySkill && itemDef.m_plrSkill !is null)
		HWP::SkillInsights::Decorate(tt, itemDef.m_plrSkill, lvl + 1, record);

	return tt;
}


ToolTip@ CreateSkillTooltip(PlayerRecord@ record, PlayerSkillDef@ skill, bool showCost)
{
	if (skill is null)
		return null;

	array<string> icons;
	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 col = vec4(0);
	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	// Title
	blocks.insertLast(ScalableBlocks::SkillTitleBlock(Resources::GetString(skill.m_name), "", vec4(1), 
		skill.m_icon, iconFrame, offset, padding + vec2(0, 8), -11, TextAlignment::Center, 0, vec4(0)));

	// Separator
	blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

	StringBuilder desc;

	AppendTagsList(desc, skill.m_tags);
	AppendSkillDesc(record, desc, skill);
	desc.Append("\n"); 

	if (skill.m_descicons !is null)
	{
		for (uint i = 0; i < skill.m_descicons.length(); i++)
			icons.insertLast(skill.m_descicons[i]);
	}

	blocks.insertLast(ScalableBlocks::TextBlock(desc.String(), col, vec2(0, 0), offset, padding));
	//if (buyable || !owned)
	if (skill.m_levelSkillCost[0] > 0 && showCost)
	{
		string costText;
		//if (!buyable)
		//	costText += "\\cff0000";

		costText += Resources::GetString(".menu.player.skills.upgrade", {{ "cost", skill.m_levelSkillCost[0] }});

		blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));
		blocks.insertLast(ScalableBlocks::TextBlock(costText, col, vec2(1, 0), offset + vec2(0, -1), padding + vec2(0, 1), 0, TextAlignment::Right));
	}

	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(Resources::GetSValue("gui/variable/itemtooltip_common.sval")); // ?
	tt.Initialize(blocks, icons, 140);
	HWP::SkillInsights::Decorate(tt, skill, record is null ? 1 : record.GetSkillLevel(skill), record);

	return tt;
}

ToolTip@ CreateCharacterPickTooltip(SValue@ params, PlayerRecord@ record)
{
	array<ScalableBlocks::Block@> blocks;

	blocks.insertLast(ScalableBlocks::CharacterPickTitleBlock(record));
	blocks.insertLast(ScalableBlocks::CharacterPickSkillsBlock(record));
	blocks.insertLast(ScalableBlocks::SeparatorBlock(null, null, null, vec2(0, 4)));

	auto tt = CharacterPickTooltip(Resources::GetSValue("gui/variable/tooltip_character_pick.sval"));
	tt.Initialize(blocks, 140, false);

	return tt;
}

ToolTip@ CreateBuildingTooltip(BuildingManagement::BuildingDef@ building, int tier)
{
	if (building is null)
		return null;

	array<ScalableBlocks::Block@> blocks;
	auto iconFrame = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(76, 210, 28, 28));

	auto sepLeft = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 417, 9, 1));
	auto sepMid = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(133, 417, 1, 1));
	auto sepRight = ScriptSprite(Resources::GetTexture2D("gui/gui.png"), vec4(124, 418, 9, 1));

	vec4 textColor = vec4(1, 0.9f, 0, 1);

	vec2 offset = vec2(0, 0);
	vec2 padding = vec2(8, 0);

	auto buildingVar = building.m_variations[tier];

	blocks.insertLast(ScalableBlocks::TitleBlock(Resources::GetString(buildingVar.m_name), Resources::GetString(".building.tier", {{"tier", tier + 1}}), textColor, building.GetIcon(), iconFrame, 
		GetQualitySprite(Item::Quality::None), offset, padding + vec2(0, 12), -11, TextAlignment::Center));

	blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

	blocks.insertLast(ScalableBlocks::TextBlock(Resources::GetString(buildingVar.m_description), textColor, vec2(0.5f, 0), offset, padding));

	blocks.insertLast(ScalableBlocks::SeparatorBlock(sepLeft, sepMid, sepRight, padding + vec2(0, 3)));

	blocks.insertLast(ScalableBlocks::TextBlock(Resources::GetString(".menu.cost"), textColor, vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));
	blocks.insertLast(ScalableBlocks::TextBlock(buildingVar.m_cost.GetText(GetLocalPlayerRecord()), vec4(1, 1, 1, 1), vec2(0.5f, 0), offset, padding, 0, TextAlignment::Center));

	blocks[blocks.length() - 1].m_heightAdd = 4;

	auto tt = ToolTip(Resources::GetSValue("gui/variable/itemtooltip_common.sval"));
	tt.Initialize(blocks, 113);

	return tt;
}
