namespace HWP
{
	namespace SkillInsights
	{
		interface Provider
		{
			bool Enabled();
			string Describe(PlayerSkillDef@ definition, int level, PlayerRecord@ record);
		}

		interface ItemSkillProvider
		{
			bool Enabled();
			string Describe(Skills::Skill@ skill, PlayerRecord@ record);
		}

		ItemSkillProvider@ g_itemSkillProvider;
		void SetItemSkillProvider(ItemSkillProvider@ provider) { @g_itemSkillProvider = provider; }

		Provider@ g_provider;
		void Set(Provider@ provider) { @g_provider = provider; }

		void DecorateItemSkill(ToolTip@ tip, Skills::Skill@ skill, PlayerRecord@ record)
		{
			if (tip is null || skill is null || record is null || record.actor is null
				|| record !is GetLocalPlayerRecord() || skill.m_owner !is record.actor
				|| g_itemSkillProvider is null || !g_itemSkillProvider.Enabled())
				return;
			string text = g_itemSkillProvider.Describe(skill, record);
			if (!text.isEmpty() && !ItemInsights::TryAppend(tip, text))
				ItemInsights::TryAppend(tip, ItemInsights::g_detailsHint);
			@ItemInsights::g_latest = tip;
		}

		void Decorate(ToolTip@ tip, PlayerSkillDef@ definition, int level, PlayerRecord@ record)
		{
			if (tip is null || definition is null || record is null || record !is GetLocalPlayerRecord()
				|| g_provider is null || !g_provider.Enabled())
				return;
			string text = g_provider.Describe(definition, max(1, level), record);
			if (!text.isEmpty() && !ItemInsights::TryAppend(tip, text))
				ItemInsights::TryAppend(tip, ItemInsights::g_detailsHint);
			@ItemInsights::g_latest = tip;
		}
	}
}
