namespace HWP
{
	namespace ItemInsights
	{
		interface Provider
		{
			bool Enabled();
			string Describe(Item::Item@ item, PlayerRecord@ record);
		}

		Provider@ g_provider;
		ITooltip@ g_latest;
		string g_detailsHint;
		void Set(Provider@ provider) { @g_provider = provider; }
		void SetDetailsHint(const string &in text) { g_detailsHint = text; }

		bool Fits(ITooltip@ tip, float extraHeight = 0, float requiredWidth = 0)
		{
			if (tip is null || g_gameMode is null)
				return false;
			vec2 size = tip.GetSize();
			return max(size.x, requiredWidth) <= float(g_gameMode.m_wndWidth) - 8
				&& size.y + extraHeight <= float(g_gameMode.m_wndHeight) - 16;
		}

		// Initialize only the new block: reinitializing the container accumulates its
		// height and rebuilds every existing BitmapString without cleaning it up.
		void Append(ToolTip@ tip, const string &in text)
		{
			TryAppend(tip, text);
		}

		bool TryAppend(ToolTip@ tip, const string &in text, float requiredWidth = 0)
		{
			if (tip is null || text.isEmpty() || tip.m_blocks is null || tip.m_blocks.m_blocks is null)
				return false;
			auto block = ScalableBlocks::TextBlock(text, vec4(0), vec2(), vec2(), vec2(8, 4));
			block.m_heightAdd = 4;
			block.SetWidth(tip.m_width, Resources::GetBitmapFont("gui/fonts/lookout7_2.fnt"),
				Resources::GetBitmapFont("gui/fonts/hw8.fnt"));
			int height = int(block.m_size.y);
			if (tip.m_blocks.m_separatorLeft !is null)
				height += tip.m_blocks.m_separatorLeft.GetHeight();
			if (!Fits(tip, height, requiredWidth))
			{
				block.Cleanup();
				return false;
			}
			tip.m_blocks.m_blocks.insertLast(block);
			tip.m_blocks.m_height += height;
			tip.m_height += height;
			return true;
		}

		ITooltip@ Decorate(ITooltip@ tooltip, Item::Item@ item)
		{
			if (g_provider is null || !g_provider.Enabled() || tooltip is null || item is null)
				return tooltip;
			auto tip = cast<ToolTip>(tooltip);
			auto comparison = cast<CompareItemTooltip>(tooltip);
			if (comparison !is null)
				@tip = comparison.m_tooltipHover;
			float width = comparison is null ? 0 : ComparisonWidth(comparison);
			DecoratePane(tip, item, width, comparison is null || Fits(comparison, 0, width));
			@g_latest = tooltip;
			return tooltip;
		}

		float ComparisonWidth(CompareItemTooltip@ comparison)
		{
			float width = comparison.GetSize().x;
			if (comparison.m_tooltipMain !is null) width += 4;
			if (comparison.m_tooltipOff !is null) width += 4;
			return width;
		}

		void DecoratePane(ToolTip@ tip, Item::Item@ item, float width, bool fits)
		{
			if (tip is null || item is null || tip.m_insightItem is item)
				return;
			@tip.m_insightItem = item;
			string text = g_provider.Describe(item, GetLocalPlayerRecord());
			if (fits && !text.isEmpty() && !TryAppend(tip, text, width))
				TryAppend(tip, g_detailsHint, width);
		}

		void DecorateComparison(CompareItemTooltip@ comparison, Item::Item@ hover, Item::Item@ main, Item::Item@ off)
		{
			if (g_provider is null || !g_provider.Enabled() || comparison is null || comparison.m_tooltipHover is null)
				return;
			float width = ComparisonWidth(comparison);
			bool fits = Fits(comparison, 0, width);
			DecoratePane(comparison.m_tooltipHover, hover, width, fits);
			DecoratePane(comparison.m_tooltipMain, main, width, fits);
			DecoratePane(comparison.m_tooltipOff, off, width, fits);
			@g_latest = comparison;
		}
	}
}
