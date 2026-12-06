namespace HWP
{
	namespace ImpactTips
	{
		bool Enabled() { return HWP::Settings::GetBool("impacttips.enabled", true); }
		string Fmt(float value) { return StatsText::FloatStr(round(value, 2)); }
		string Text(const string &in key) { return Resources::GetString(".hwp.impacttips." + key); }
		string SkillName(Skills::Skill@ skill)
		{
			return skill.m_name.substr(0, 1) == "." ? Resources::GetString(skill.m_name) : skill.m_name;
		}

		bool IsActive(Item::Item@ item, PlayerRecord@ record)
		{
			auto trinket = cast<Item::Trinket>(item);
			if (trinket !is null)
				return record.trinketInventory.HasItem(trinket);
			for (uint i = 0; i < record.equipped.m_items.length(); i++)
				if (record.equipped.m_items[i] is item)
					return true;
			return false;
		}

		// A hover must never rebuild the live player's modifiers or try an equip.
		// Suppress even the narrow power estimate when known conversion machinery
		// could change the contribution of a raw DamagePowerAdd.
		bool HasConversions(PlayerRecord@ record)
		{
			PlayerModifierCollection@ collection = record.modifiers;
			for (uint i = 0; i < collection.m_statModifiers.length(); i++)
			{
				auto mod = collection.m_statModifiers[i].m_statMod;
				if (cast<Modifiers::ConvertStat>(mod) !is null || cast<Modifiers::ConvertStatExpression>(mod) !is null
					|| cast<Modifiers::StatBasedBonus>(mod) !is null || cast<Modifiers::StatBasedMulBonus>(mod) !is null)
					return true;
			}
			return false;
		}

		bool PowerChange(float current, float direct, bool active, float &out percent)
		{
			float before = Tweak::DamagePowerDivisor + current;
			float after = before + (active ? -direct : direct);
			percent = 0;
			if (before <= 0 || after <= 0)
				return false;
			percent = (after / before - 1) * 100;
			return true;
		}

		string PowerLine(const string &in channel, int current, int direct, bool active, bool conversions)
		{
			if (direct == 0)
				return "";
			string text = Resources::GetString(".hwp.impacttips.power", {{"channel", Text(channel)}, {"power", direct}});
			float percent;
			if (!conversions && PowerChange(current, direct, active, percent))
				text += "\n" + Resources::GetString(active ? ".hwp.impacttips.remove" : ".hwp.impacttips.add", {{"change", Fmt(percent)}});
			return text + "\n";
		}

		class ItemProvider : HWP::ItemInsights::Provider
		{
			bool Enabled() { return HWP::ImpactTips::Enabled(); }

			string Describe(Item::Item@ item, PlayerRecord@ record)
			{
				if (!Enabled() || record is null || record.actor is null)
					return "";
				array<Modifiers::IModifier@>@ mods;
				float intensity = 1;
				auto equipment = cast<Equipment::Equipment>(item);
				auto trinket = cast<Item::Trinket>(item);
				if (equipment !is null)
				{
					@mods = equipment.GetModifiers();
					intensity = equipment.GetModifierIntensity();
				}
				else if (trinket !is null)
					@mods = trinket.GetModifiers(record);
				else
					return "";
				string weapon = WeaponDamageText(item, record);
				if (mods is null)
					return weapon.isEmpty() ? Text("unsupported_short") : weapon + "\n" + Text("unsupported_short");

				int attackPower = 0, spellPower = 0;
				float attackDamage = 0, spellDamage = 0;
				string cooldowns;
				bool partial = false;
				for (uint i = 0; i < mods.length(); i++)
				{
					auto power = cast<Modifiers::DamagePowerAdd>(mods[i]);
					auto damage = cast<Modifiers::Damage>(mods[i]);
					auto skill = cast<Modifiers::BaseSkillModifier>(mods[i]);
					if (power !is null && power.m_conditionals.isEmpty())
					{
						attackPower += Modifiers::lerp(power.m_AttackPower, intensity);
						spellPower += Modifiers::lerp(power.m_SpellPower, intensity);
					}
					else if (damage !is null && damage.m_conditionals.isEmpty())
					{
						attackDamage += Modifiers::lerp(damage.m_attackMul, intensity) - 1;
						spellDamage += Modifiers::lerp(damage.m_spellMul, intensity) - 1;
					}
					else if (skill !is null && skill.m_conditionals.isEmpty())
					{
						float mul = Modifiers::lerp(skill.m_cooldownMul, intensity);
						if (mul != 1)
							cooldowns += Resources::GetString(".hwp.impacttips.cooldown", {{"mul", Fmt(mul)}}) + "\n";
						partial = true;
					}
					else
						partial = true;
				}
				bool active = IsActive(item, record);
				bool conversions = HasConversions(record);
				for (uint i = 0; i < mods.length(); i++)
					if (cast<Modifiers::ConvertStat>(mods[i]) !is null || cast<Modifiers::ConvertStatExpression>(mods[i]) !is null
						|| cast<Modifiers::StatBasedBonus>(mods[i]) !is null || cast<Modifiers::StatBasedMulBonus>(mods[i]) !is null)
						conversions = true;
				if (attackPower == 0 && spellPower == 0 && attackDamage == 0 && spellDamage == 0 && cooldowns.isEmpty())
					return weapon.isEmpty() ? Text("unsupported_short") : weapon + "\n" + Text("unsupported_short");
				string result = weapon.isEmpty() ? "" : weapon + "\n";
				result += PowerLine("attack", record.currStats.AttackPower, attackPower, active, conversions);
				result += PowerLine("spell", record.currStats.SpellPower, spellPower, active, conversions);
				if (attackPower != 0 || spellPower != 0)
					result += Text(conversions ? "conversions" : "power_scope") + "\n";
				if (attackDamage != 0)
					result += Resources::GetString(".hwp.impacttips.damage", {{"channel", Text("attack")}, {"change", Fmt(attackDamage * 100)}}) + "\n";
				if (spellDamage != 0)
					result += Resources::GetString(".hwp.impacttips.damage", {{"channel", Text("spell")}, {"change", Fmt(spellDamage * 100)}}) + "\n";
				if (!cooldowns.isEmpty())
					result += cooldowns + Text("cooldown_scope") + "\n";
				if (partial)
					result += Text("partial");
				return result;
			}
		}

		class ItemSkillProvider : HWP::SkillInsights::ItemSkillProvider
		{
			bool Enabled() { return HWP::ImpactTips::Enabled(); }
			string Describe(Skills::Skill@ skill, PlayerRecord@ record)
			{
				if (skill is null || record is null || record.actor is null || skill.m_owner !is record.actor)
					return "";
				return HitDamageText(skill, record);
			}
		}

		class SkillProvider : HWP::SkillInsights::Provider
		{
			bool Enabled() { return HWP::ImpactTips::Enabled(); }
			string Describe(PlayerSkillDef@ definition, int level, PlayerRecord@ record)
			{
				string text = DefinitionDamageText(definition, level, record);
				if (!text.isEmpty() && record.GetSkillLevel(definition) <= 0)
					return Resources::GetString(".menu.loadgame.charlevel", {{ "level", level }}) + "\n" + text;
				return text;
			}
		}

		string SkillText(Skills::Skill@ skill, PlayerRecord@ record)
		{
			if (skill is null || record is null || record.actor !is skill.m_owner)
				return "";
			string text = Text("live") + "\n";
			text += HitDamageText(skill, record);
			bool attack = skill.m_type == PlayerSkillType::MainHand || skill.m_type == PlayerSkillType::OffHand;
			bool spell = skill.m_type == PlayerSkillType::Spell || skill.m_type == PlayerSkillType::Mod || skill.m_type == PlayerSkillType::Combo;
			if (attack || spell)
			{
				int power = attack ? record.currStats.AttackPower : record.currStats.SpellPower;
				text += Resources::GetString(".hwp.impacttips.term", {{"channel", Text(attack ? "attack" : "spell")},
					{"mul", Fmt((Tweak::DamagePowerDivisor + power) / Tweak::DamagePowerDivisor)}}) + "\n";
			}
			auto playerSkill = cast<Skills::PlayerSkill>(skill);
			auto activeSkill = cast<Skills::ActiveSkill>(skill);
			if (playerSkill !is null || activeSkill !is null)
			{
				int base = playerSkill !is null ? playerSkill.m_cooldown : activeSkill.m_cooldown;
				int left = playerSkill !is null ? playerSkill.m_cooldownC : activeSkill.m_cooldownC;
				text += Resources::GetString(".hwp.impacttips.cd", {{"seconds", Fmt(max(0, int(base * skill.m_modCooldownMul)) / 1000.0f)}}) + "\n";
				text += Resources::GetString(".hwp.impacttips.ready", {{"seconds", Fmt(max(0, left) / 1000.0f)}}) + "\n";
			}
			if (g_inTown)
				return text + Text("town");
			int64 damage = record.statsRun.GetStatCurr(HashString("damage-dealt-" + skill.m_skillId));
			text += damage > 0 ? Resources::GetString(".hwp.impacttips.recorded", {{"damage", formatThousands(damage, true)}}) : Text("empty");
			return text + "\n" + Text("record_scope");
		}

		void SettingChanged(const string &in key)
		{
			if (key != "impacttips.enabled" || Enabled())
				return;
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (gm !is null && gm.m_windowManager.m_tooltip is HWP::ItemInsights::g_latest)
				gm.m_windowManager.CloseTooltip();
			@HWP::ItemInsights::g_latest = null;
		}

		void Summary(array<string>@ args)
		{
			if (!Enabled())
				return;
			auto record = GetLocalPlayerRecord();
			if (record is null)
				return;
			auto player = cast<PlayerBase>(record.actor);
			if (player is null)
				return;
			for (uint i = 0; i < player.m_skills.length(); i++)
			{
				auto skill = player.m_skills[i];
				if (skill is null || skill.m_hiddenFromPlrMenu)
					continue;
				HWP::Commands::Reply(SkillName(skill) + ":\n" + SkillText(skill, record));
			}
		}

		class InspectOption : HWP::Options::Option
		{
			string Title() override { return Text("inspect_action"); }
			string Value() override { return Text("open"); }
			void Next() override { OpenInspector(); }
		}

		void OpenInspector()
		{
			auto gm = cast<BaseGameMode>(g_gameMode);
			if (!Enabled() || gm is null || GetLocalPlayerRecord() is null
				|| cast<HWPImpactInspector>(gm.m_windowManager.GetCurrentWindow()) !is null)
				return;
			if (gm.m_wndWidth < 200 || gm.m_wndHeight < 180)
			{
				HWP::Commands::Reply(Text("small_view"));
				return;
			}
			gm.m_windowManager.AddWindowObject(HWPImpactInspector(gm.m_guiBuilder));
		}

		void InspectCommand(array<string>@ args) { OpenInspector(); }
	}
}

namespace Modules
{
	class HWPImpactTipsModule : Module
	{
		HWPImpactTipsModule()
		{
			super("hwp-impacttips");
			HWP::ItemInsights::Set(HWP::ImpactTips::ItemProvider());
			HWP::SkillInsights::Set(HWP::ImpactTips::SkillProvider());
			HWP::SkillInsights::SetItemSkillProvider(HWP::ImpactTips::ItemSkillProvider());
			HWP::ItemInsights::SetDetailsHint(HWP::ImpactTips::Text("details_hint"));
			HWP::Options::Register("impacttips.inspect", HWP::ImpactTips::InspectOption());
			HWP::Commands::OnSettingChanged(HWP::Commands::SettingListener(HWP::ImpactTips::SettingChanged));
			HWP::Commands::Register("impact", ": calculated hit damage, cooldowns and recorded run damage", HWP::Commands::Handler(HWP::ImpactTips::Summary));
			HWP::Commands::Register("inspectimpact", ": open the paged skill/item inspector", HWP::Commands::Handler(HWP::ImpactTips::InspectCommand));
			HWP::Log("impacttips", "ready");
		}
	}
}
