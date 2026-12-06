class CompareItemTooltip : ITooltip
{
	ToolTip@ m_tooltipHover;
	ToolTip@ m_tooltipMain;
	ToolTip@ m_tooltipOff;

	array<string>@ m_icons;

	CompareItemTooltip() {}

	array<string>@ GetShownIcons() { return m_icons; }

	void Initialize()
	{
		@m_icons = array<string>();
		
		AddIcons(m_tooltipMain);
		AddIcons(m_tooltipOff);
		AddIcons(m_tooltipHover);
	}

	void Cleanup()
	{
		if (m_tooltipMain !is null)
			m_tooltipMain.Cleanup();
		@m_tooltipMain = null;
		
		if (m_tooltipOff !is null)
			m_tooltipOff.Cleanup();
		@m_tooltipOff = null;
		
		if (m_tooltipHover !is null)
			m_tooltipHover.Cleanup();
		@m_tooltipHover = null;
	}

	void AddIcons(ToolTip@ tt)
	{
		if (tt is null)
			return;
		
		auto icons = tt.GetShownIcons();
		if (icons is null)
			return;
		
		for (uint i = 0; i < icons.length(); i++)
			m_icons.insertLast(icons[i]);
	}

	vec2 GetSize()
	{
		vec2 size = vec2(m_tooltipHover.m_width, m_tooltipHover.m_height);

		if (m_tooltipMain !is null)
		{
			size.x += m_tooltipMain.m_width;
			size.y = max(m_tooltipMain.m_height, size.y);
		}

		if (m_tooltipOff !is null)
		{
			size.x += m_tooltipOff.m_width;
			size.y = max(m_tooltipOff.m_height, size.y);
		}

		return size;
	}

	void Draw(SpriteBatch& sb, vec2 pos)
	{
		int offset = 0;
		if (m_tooltipMain !is null)
		{
			if (m_tooltipOff !is null)
			{
				m_tooltipMain.Draw(sb, pos);
				m_tooltipOff.Draw(sb, pos + vec2(m_tooltipMain.m_width + 4, 0));
				offset = m_tooltipMain.m_width + m_tooltipOff.m_width + 8;
			}
			else
			{
				m_tooltipMain.Draw(sb, pos);
				offset = m_tooltipMain.m_width + 4;
			}
		}
		else if (m_tooltipOff !is null)
		{
			m_tooltipOff.Draw(sb, pos);
			offset = m_tooltipOff.m_width + 4;
		}

		m_tooltipHover.Draw(sb, pos + vec2(offset, 0));
	}
}

CompareItemTooltip@ CreateCompareItemTooltip(SValue@ hoverParams, SValue@ mainParams, SValue@ offParams,
	Item::Item@ hover, Item::Item@ main, Item::Item@ off, int hoverPrice, int mainPrice, int offPrice)
{
	auto ctt = CompareItemTooltip();

	@ctt.m_tooltipHover = CreateItemTooltip(hoverParams, hover, hoverPrice, 1, false, false);
	@ctt.m_tooltipMain = CreateItemTooltip(mainParams, main, mainPrice, 1, true, false);
	@ctt.m_tooltipOff = CreateItemTooltip(offParams, off, offPrice, 1, true, false);

	ctt.Initialize();
	HWP::ItemInsights::DecorateComparison(ctt, hover, main, off);
	return ctt;
}
