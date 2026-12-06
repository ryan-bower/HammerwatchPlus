class HWPImpactSkillHUD : HUDComponent
{
	HUD@ m_hud;
	ToolTip@ m_tip;
	Skills::Skill@ m_hovered;
	vec2 m_mouse;
	int m_refresh;

	HWPImpactSkillHUD(HUD@ hud, GUIBuilder@ builder)
	{
		super(builder, "");
		@m_hud = hud;
		m_drawOnTop = true;
	}

	void Clear()
	{
		if (m_tip !is null)
			m_tip.Cleanup();
		@m_tip = null;
		@m_hovered = null;
		m_refresh = 0;
	}

	Skills::Skill@ Under(Widget@ widget, HUDPlayer@ component, int depth = 0)
	{
		if (widget is null || !widget.m_visible || depth > 16)
			return null;
		auto icon = cast<SkillWidget>(widget);
		if (icon !is null && icon.Enabled())
		{
			vec2 origin = (icon.m_origin + component.m_offset) * component.m_scale;
			if (m_mouse.x >= origin.x && m_mouse.x < origin.x + icon.m_width * component.m_scale
				&& m_mouse.y >= origin.y && m_mouse.y < origin.y + icon.m_height * component.m_scale)
			{
				if (icon.m_plrSkill !is null)
					return icon.m_plrSkill;
				return icon.m_skill;
			}
		}
		for (uint i = 0; i < widget.m_children.length(); i++)
		{
			auto skill = Under(widget.m_children[i], component, depth + 1);
			if (skill !is null)
				return skill;
		}
		return null;
	}

	void Update(int dt, PlayerRecord@ record) override
	{
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (!HWP::ImpactTips::Enabled() || gm is null || gm.m_windowManager.GetCurrentWindow() !is null
			|| record is null || record !is GetLocalPlayerRecord() || record.actor is null)
		{
			Clear();
			return;
		}
		m_mouse = GetGameModeMousePosition() / g_gameMode.m_wndScale;
		Skills::Skill@ skill;
		for (uint i = 0; i < m_hud.m_components.length(); i++)
		{
			auto component = cast<HUDPlayer>(m_hud.m_components[i]);
			if (component !is null && component.IsVisible())
				@skill = Under(component.m_widget, component);
			if (skill !is null)
				break;
		}
		if (skill is null || skill.m_owner !is record.actor)
		{
			Clear();
			return;
		}
		m_refresh -= dt;
		if (skill is m_hovered && m_refresh > 0)
			return;
		Clear();
		string text = HWP::ImpactTips::SkillText(skill, record);
		@m_tip = CreateTitledTooltip(Resources::GetSValue("gui/variable/itemtooltip_common.sval"),
			HWP::ImpactTips::SkillName(skill), text, null, null);
		if (!HWP::ItemInsights::Fits(m_tip))
		{
			m_tip.Cleanup();
			@m_tip = CreateTitledTooltip(Resources::GetSValue("gui/variable/itemtooltip_common.sval"),
				HWP::ImpactTips::Text("live"), HWP::ImpactTips::Text("details_hint"), null, null);
			if (!HWP::ItemInsights::Fits(m_tip))
			{
				Clear();
				return;
			}
		}
		@m_hovered = skill;
		m_refresh = 250;
	}

	void Draw(SpriteBatch& batch, int idt) override
	{
		auto gm = cast<BaseGameMode>(g_gameMode);
		if (m_tip is null || !HWP::ImpactTips::Enabled() || gm is null || gm.m_windowManager.GetCurrentWindow() !is null
			|| !HWP::ItemInsights::Fits(m_tip))
			return;
		vec2 size = m_tip.GetSize();
		vec2 pos = m_mouse + vec2(8, -size.y - 6);
		pos.x = max(0.0f, min(pos.x, float(g_gameMode.m_wndWidth) - size.x - 2));
		pos.y = max(0.0f, min(pos.y, float(g_gameMode.m_wndHeight) - size.y - 2));
		mat4 transform;
		transform *= g_gameMode.m_wndInvScaleTransform;
		transform *= mat::scale(mat4(), g_gameMode.m_wndScale);
		batch.PushTransformation(transform);
		m_tip.Draw(batch, vec2(int(pos.x), int(pos.y)));
		batch.PopTransformation();
	}
}

namespace HWPImpactSkills
{
	[Hook]
	void HUDConstructor(HUD@ hud, GUIBuilder@ builder)
	{
		hud.m_components.insertLast(HWPImpactSkillHUD(hud, builder));
	}
}
