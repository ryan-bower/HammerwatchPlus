namespace HWP
{
	namespace ImpactTips
	{
		uint Utf8Boundary(const string &in text, uint end)
		{
			while (end > 0 && end < text.length() && (uint(text[end]) & 0xc0) == 0x80)
				end--;
			return end;
		}

		bool TextFits(BitmapFont@ font, const string &in text, int width, int height)
		{
			auto measured = font.BuildText(text, width);
			bool fits = measured.GetWidth() <= width && measured.GetHeight() <= height;
			measured.Cleanup();
			return fits;
		}

		// Measured pages retain every source byte; UTF-8 code points are never split.
		// The original text remains available if the viewport cannot fit one glyph.
		array<string>@ Pages(const string &in text, int width, int height)
		{
			array<string> pages;
			auto font = Tweak::ParseStringToFont("text");
			uint start = 0;
			while (start < text.length())
			{
				int low = 1, high = int(text.length() - start), best = 0;
				while (low <= high)
				{
					int middle = low + (high - low) / 2;
					int length = int(Utf8Boundary(text, start + uint(middle)) - start);
					if (length > 0 && TextFits(font, text.substr(start, length), width, height))
					{
						best = length;
						low = middle + 1;
					}
					else if (length == 0)
						low = middle + 1;
					else
						high = middle - 1;
				}
				if (best == 0)
					return array<string>();
				if (start + uint(best) < text.length())
				{
					string prefix = text.substr(start, best);
					int boundary = max(prefix.findLast("\n"), prefix.findLast(" "));
					if (boundary > best / 2)
						best = boundary + 1;
				}
				pages.insertLast(text.substr(start, best));
				start += uint(best);
			}
			if (pages.isEmpty())
				pages.insertLast("");
			return pages;
		}
	}
}

class HWPImpactInspector : AWindowObject
{
	array<Skills::Skill@> m_skills;
	array<Item::Item@> m_items;
	array<string>@ m_pages;
	bool m_itemMode;
	int m_entry;
	int m_page;
	int m_refresh;
	int m_width, m_height;
	int m_textHeight;
	string m_sourceText;
	PlayerRecord@ m_record;
	TextWidget@ m_body;
	TextWidget@ m_pageText;

	HWPImpactInspector(GUIBuilder@ builder)
	{
		super(builder, "gui/hwp_impact_inspector.gui");
		@m_record = GetLocalPlayerRecord();
		@m_body = cast<TextWidget>(m_widget.GetWidgetById("impact-body"));
		@m_pageText = cast<TextWidget>(m_widget.GetWidgetById("impact-page"));
		@m_pages = array<string>();
		Refresh();
		// Do not leave controller focus on the disabled, already-selected Skills tab.
		ivec2 initial = Count() > 1 ? ivec2(1, 1) : ivec2(1, 0);
		m_input.m_interactableIndex = initial;
		m_input.m_interactableIndexNonMouseHover = initial;
		OnInteractableIndexChanged();
	}

	void Button(const string &in id, int x, int y, int width)
	{
		auto button = m_widget.GetWidgetById(id);
		button.m_offset = vec2(x, y);
		button.m_width = width;
	}

	void Resize()
	{
		m_width = max(1, min(360, g_gameMode.m_wndWidth - 8));
		m_height = max(1, min(280, g_gameMode.m_wndHeight - 8));
		auto panel = m_widget.GetWidgetById("impact-panel");
		panel.m_width = m_width;
		panel.m_height = m_height;
		int half = max(1, (m_width - 20) / 2);
		auto title = cast<TextWidget>(m_widget.GetWidgetById("impact-title"));
		title.SetText(HWP::ImpactTips::Text("inspect_title"), max(1, m_width - 16), TextAlignment::Center);
		int modesY = 12 + title.m_height;
		int textY = modesY + 26;
		m_textHeight = m_height - 78 - textY;
		Button("impact-skills", 8, modesY, half);
		Button("impact-items", 12 + half, modesY, half);
		Button("impact-previous", 8, m_height - 70, half);
		Button("impact-next", 12 + half, m_height - 70, half);
		Button("impact-page-previous", 8, m_height - 48, half);
		Button("impact-page-next", 12 + half, m_height - 48, half);
		Button("impact-close", max(8, m_width - 88), m_height - 26, min(80, half));
		auto clip = m_widget.GetWidgetById("impact-clip");
		clip.m_offset = vec2(8, textY);
		clip.m_width = max(1, m_width - 16);
		clip.m_height = max(1, m_textHeight);
		m_pageText.m_offset = vec2(8, m_height - 23);
		Invalidate();
	}

	void Collect()
	{
		Skills::Skill@ previousSkill;
		Item::Item@ previousItem;
		if (m_itemMode && m_entry >= 0 && m_entry < int(m_items.length()))
			@previousItem = m_items[m_entry];
		if (!m_itemMode && m_entry >= 0 && m_entry < int(m_skills.length()))
			@previousSkill = m_skills[m_entry];
		m_skills.resize(0);
		m_items.resize(0);
		auto player = cast<PlayerBase>(m_record.actor);
		for (uint i = 0; player !is null && i < player.m_skills.length(); i++)
			if (player.m_skills[i] !is null && !player.m_skills[i].m_hiddenFromPlrMenu)
				m_skills.insertLast(player.m_skills[i]);
		for (uint i = 0; i < m_record.equipped.m_items.length(); i++)
			if (m_record.equipped.m_items[i] !is null)
				m_items.insertLast(m_record.equipped.m_items[i]);
		for (uint i = 0; i < m_record.equipInventory.m_items.length(); i++)
			if (m_record.equipInventory.m_items[i] !is null)
				m_items.insertLast(m_record.equipInventory.m_items[i]);
		for (uint i = 0; i < m_record.trinketInventory.m_items.length(); i++)
			if (m_record.trinketInventory.m_items[i] !is null)
				m_items.insertLast(m_record.trinketInventory.m_items[i]);
		int found = m_itemMode ? m_items.findByRef(previousItem) : m_skills.findByRef(previousSkill);
		if (found >= 0)
			m_entry = found;
		m_entry = clamp(m_entry, 0, max(0, Count() - 1));
	}

	int Count() { return int(m_itemMode ? m_items.length() : m_skills.length()); }

	void DrawPage()
	{
		m_page = clamp(m_page, 0, max(0, int(m_pages.length()) - 1));
		m_body.SetText(m_pages.isEmpty() ? HWP::ImpactTips::Text("small_view") : m_pages[m_page], max(1, m_width - 16));
		m_pageText.SetText(Resources::GetString(".hwp.impacttips.page", {{"page", m_page + 1}, {"pages", max(1, int(m_pages.length()))}}),
			max(1, m_width - 112));
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-previous")).m_enabled = m_entry > 0;
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-next")).m_enabled = m_entry + 1 < Count();
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-page-previous")).m_enabled = m_page > 0;
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-page-next")).m_enabled = m_page + 1 < int(m_pages.length());
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-skills")).m_enabled = m_itemMode;
		cast<AInteractableWidget>(m_widget.GetWidgetById("impact-items")).m_enabled = !m_itemMode;
		Invalidate();
	}

	void Refresh()
	{
		m_refresh = 250;
		if (g_gameMode.m_wndWidth < 200 || g_gameMode.m_wndHeight < 180)
		{
			HWP::Commands::Reply(HWP::ImpactTips::Text("small_view"));
			m_closing = true;
			return;
		}
		if (!HWP::ImpactTips::Enabled() || m_record is null || m_record !is GetLocalPlayerRecord() || m_record.actor is null)
		{
			m_closing = true;
			return;
		}
		bool resized = m_width != min(360, g_gameMode.m_wndWidth - 8) || m_height != min(280, g_gameMode.m_wndHeight - 8);
		if (resized)
			Resize();
		if (m_textHeight < m_body.m_font.GetLineHeight())
		{
			HWP::Commands::Reply(HWP::ImpactTips::Text("small_view"));
			m_closing = true;
			return;
		}
		Collect();
		string text = HWP::ImpactTips::Text("no_entries");
		if (Count() > 0 && !m_itemMode)
			text = HWP::ImpactTips::SkillName(m_skills[m_entry]) + "\n\n" + HWP::ImpactTips::SkillText(m_skills[m_entry], m_record);
		else if (Count() > 0)
		{
			HWP::ImpactTips::ItemProvider provider;
			text = m_items[m_entry].GetName() + "\n\n" + provider.Describe(m_items[m_entry], m_record);
		}
		text = HWP::Commands::Plain(text);
		if (resized || text != m_sourceText)
		{
			m_sourceText = text;
			@m_pages = HWP::ImpactTips::Pages(text, max(1, m_width - 16), m_textHeight);
		}
		DrawPage();
	}

	void OnFunc(Widget@ sender, const string &in name) override
	{
		if (name == "close")
		{
			m_closing = true;
			m_manager.CloseWindow(this);
			return;
		}
		if (name == "page-previous" || name == "page-next")
		{
			m_page += name == "page-next" ? 1 : -1;
			DrawPage();
			return;
		}
		if (name == "skills" || name == "items")
		{
			m_itemMode = name == "items";
			m_skills.resize(0);
			m_items.resize(0);
			m_entry = 0;
		}
		else if (name == "previous" || name == "next")
			m_entry = clamp(m_entry + (name == "next" ? 1 : -1), 0, max(0, Count() - 1));
		m_page = 0;
		Refresh();
	}

	bool Update(int ms, GameInput& gameInput, MenuInput& menuInput) override
	{
		bool closing = AWindowObject::Update(ms, gameInput, menuInput);
		m_refresh -= ms;
		if (!closing && m_refresh <= 0)
			Refresh();
		return closing || m_closing;
	}
}
