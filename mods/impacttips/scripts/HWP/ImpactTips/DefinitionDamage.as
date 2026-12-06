namespace HWP
{
	namespace ImpactTips
	{
		void DefinitionEffects(HitDamagePreview@ result, array<SValue@>@ params, const string &in prefix, const string &in label)
		{
			auto entries = GetParamArray(result.player.m_unit, params, prefix + "effects", false);
			if (entries is null)
			{
				auto single = GetParamDictionary(result.player.m_unit, params, prefix + "effect", false);
				if (single is null)
					return;
				@entries = array<SValue@>();
				entries.insertLast(single);
			}
			result.RawEffectEntries(entries, label, 0);
		}

		void DefinitionAction(HitDamagePreview@ result, SValue@ data, int depth)
		{
			if (data is null || depth > 8 || ++result.visited > 128)
			{
				result.Omit("action traversal limit or missing action");
				return;
			}
			if (data.GetType() == SValueType::Array)
			{
				auto entries = data.GetArray();
				for (uint i = 0; i < entries.length(); i++)
				{
					if (result.visited >= 128) { result.Omit("action traversal limit"); break; }
					DefinitionAction(result, entries[i], depth + 1);
				}
				return;
			}
			if (data.GetType() != SValueType::Dictionary)
			{
				result.Omit("invalid action data");
				return;
			}
			auto unit = result.player.m_unit;
			string type = GetParamString(unit, data, "class", false);
			if (ReadCustomAction(result, data, type, depth))
				return;
			if (type == "MeleeSwing" || type == "Hitscan" || type == "HitscanSpread" || type == "HitscanFan" || type == "HitscanSpreadFan")
			{
				result.RawEffects(data, "", "hit_direct", 0);
				if (GetParamArray(unit, data, "miss-effects", false) !is null || GetParamDictionary(unit, data, "miss-effect", false) !is null)
					result.Omit("miss effects depend on missing a target", true);
			}
			else if (type == "ShootProjectile" || type == "ShootProjectileFan" || type == "ShootProjectileWalkSpread" || type == "ShootProjectilesExpr" || type == "Nova")
			{
				string path = GetParamString(unit, data, "projectile", false);
				if (path.isEmpty()) result.Omit("missing projectile producer");
				else result.Projectile(Resources::GetUnitProducer(path));
			}
			else if (type == "Explode")
			{
				if (GetParamBool(unit, data, "split-effect-intensity", false, false))
					result.Omit("explosion intensity depends on targets", true);
				else
					result.RawEffects(data, "", "hit_explosion", 0);
			}
			else if (type == "ChainAction")
			{
				auto links = GetParamArray(unit, data, "links", false);
				if (links is null) { result.Omit("missing chain links"); return; }
				for (uint i = 0; i < links.length(); i++)
				{
					if (result.visited >= 128) { result.Omit("chain traversal limit"); break; }
					result.visited++;
					string link = GetParamString(unit, links[i], "class", false);
					if (GetParamFloat(unit, links[i], "intensity-mul", false, 1.0f) != 1.0f)
					{ result.Omit("chain intensity differs from full intensity", true); break; }
					if (link == "ChainActionHitscanLink" || link == "ChainActionHitscanFanLink" || link == "ChainActionAreaCircleLink")
					{
						result.RawEffects(links[i], "", "hit_direct", 0);
						if ((link == "ChainActionHitscanLink" || link == "ChainActionHitscanFanLink") &&
							(GetParamArray(unit, links[i], "miss-effects", false) !is null || GetParamDictionary(unit, links[i], "miss-effect", false) !is null))
							result.Omit("miss effects depend on missing a target", true);
					}
					else result.Omit("unrecognized chain link: " + link);
				}
				result.Omit("chain applications depend on previous hits", true);
			}
			else if (type == "Damage" || type == "PlayerDamage" || type == "StatBasedDamage" || type == "DamagePenetration" || type == "Heal" || type == "PlaySound" || type == "HPBasedDamage" || type == "HPBasedDamageTagged" || type == "SpawnUnit" || type == "ApplyBuff" || type == "ApplyBuffList" || type == "AddStacks")
			{
				array<SValue@> entries = { data };
				result.RawEffectEntries(entries, "hit_direct", 0);
			}
			else
				result.Omit(type.isEmpty() ? "action modifier changes targeting, intensity or conditions" : "unrecognized action: " + type, type.isEmpty());
		}

		HitDamagePreview@ DefinitionPreview(PlayerSkillDef@ definition, int level, PlayerRecord@ record)
		{
			if (definition !is null && record !is null && definition.m_type == PlayerSkillType::Mod &&
				definition.m_idHash == HashString("hwp_fs_snipe_recoil") && level > 0 &&
				level <= int(definition.m_levelParams.length()))
			{
				auto player = cast<PlayerBase>(record.actor);
				auto parent = definition.m_parentSkill;
				if (player !is null && parent !is null && parent !is definition && parent.m_type != PlayerSkillType::Mod)
				{
					bool linked = false;
					for (uint i = 0; i < parent.m_modSkills.length(); i++)
						if (parent.m_modSkills[i] is definition) linked = true;
					array<SValue@> ownParams = { definition.m_levelParams[0] };
					if (level > 1) ownParams.insertAt(0, definition.m_levelParams[level - 1]);
					int parentRank = record.GetSkillLevel(parent);
					if (linked && parentRank > 0 && parentRank <= int(parent.m_levelParams.length()) &&
						GetParamString(player.m_unit, ownParams, "class", false) == "HWPFirearmsSnipeRecoil")
						return DefinitionPreviewWithModifier(parent, parentRank, record, definition, level);
				}
				HitDamagePreview unavailable(player, parent is null ? PlayerSkillType::None : parent.m_type, parent is null ? 0 : parent.m_idHash, 1.0f);
				unavailable.Omit("parent skill projection unavailable: invalid parent, rank or modifier class");
				return unavailable;
			}
			return DefinitionPreviewWithModifier(definition, level, record, null, 0);
		}

		HitDamagePreview@ DefinitionPreviewWithModifier(PlayerSkillDef@ definition, int level, PlayerRecord@ record, PlayerSkillDef@ overrideDef, int overrideRank)
		{
			auto player = record is null ? null : cast<PlayerBase>(record.actor);
			HitDamagePreview result(player, definition is null ? PlayerSkillType::None : definition.m_type, definition is null ? 0 : definition.m_idHash, 1.0f);
			if (player is null || definition is null || level < 1 || level > int(definition.m_levelParams.length()))
			{
				result.reason = "missing player, definition or requested rank";
				return result;
			}
			array<SValue@> params = { definition.m_levelParams[0] };
			auto live = player.GetSkill(definition.m_idHash);
			if (overrideDef !is null)
				result.Omit("Parent skill projection for modifier rank; no standalone cast; current stats; equipment/stat changes excluded", true);
			if (overrideDef is null && record.GetSkillLevel(definition) == level && live !is null)
				result.sourceMultiplier = live.m_modDamageMul;
			else
				result.Omit("base forecast: skill damage modifiers excluded", true);
			if (level > 1) params.insertAt(0, definition.m_levelParams[level - 1]);
			for (uint i = 0; i < definition.m_modSkills.length(); i++)
			{
				auto mod = definition.m_modSkills[i];
				int rank = mod is overrideDef ? overrideRank : record.GetSkillLevel(mod);
				if (rank <= 0) continue;
				if (mod.m_levelParams.isEmpty() || rank > int(mod.m_levelParams.length()))
				{ result.Omit("owned modifier rank unavailable"); return result; }
				params.insertAt(0, mod.m_levelParams[0]);
				if (rank > 1) params.insertAt(0, mod.m_levelParams[rank - 1]);
			}
			array<SValue@> previous = player.m_currSkillData;
			player.m_currSkillData.resize(0);
			for (uint i = 0; i < params.length(); i++)
			{
				if (params[i] is null) { result.Omit("missing skill parameters"); continue; }
				auto binds = params[i].GetDictionaryEntry("binds");
				if (binds !is null) player.m_currSkillData.insertLast(binds);
			}
			string type = GetParamString(player.m_unit, params, "class", false);
			bool parentModifier = definition.m_type == PlayerSkillType::Mod && definition.m_parentSkill !is null && type.isEmpty();
			for (uint i = 0; parentModifier && i < params.length(); i++)
			{
				if (params[i] is null || params[i].GetType() != SValueType::Dictionary)
				{ parentModifier = false; break; }
				auto binds = params[i].GetDictionaryEntry("binds");
				if (binds !is null && binds.GetType() != SValueType::Dictionary)
				{ parentModifier = false; break; }
			}
			if (parentModifier && (!result.partial || result.reason == "base forecast: skill damage modifiers excluded"))
			{
				result.partial = true;
				result.classification = "conditional";
				result.reason = "Modifier for parent skill; no standalone cast. Can change parent/triggered damage.";
			}
			else if (type.isEmpty())
			{
				result.Omit("missing skill class; standalone behavior cannot be determined");
				result.classification = "unknown";
			}
			else if (type == "Skills::PassiveSkill")
				result.Omit("passive modifiers may trigger effects", true);
			else if (type == "Skills::ManaShield")
				result.Omit("mana shield reduces incoming damage; modifiers may trigger effects", true);
			else if (type == "Skills::CelestialOrbs")
			{
				DefinitionEffects(result, params, "", "hit_direct");
				result.Omit("full-intensity orb application; targets and timing vary, and passive modifiers may trigger effects", true);
			}
			else if (type == "Skills::ShootProjectile" || type == "Skills::ShootProjectileFan" || type == "Skills::ShootProjectileTarget")
			{
				string path = GetParamString(player.m_unit, params, "projectile", false);
				if (path.isEmpty()) result.Omit("missing projectile producer");
				else result.Projectile(Resources::GetUnitProducer(path));
			}
			else if (type == "Skills::ShootBeam" || type == "Skills::ShootChargedBeam")
			{
				DefinitionEffects(result, params, "", "hit_direct");
				if (GetParamInt(player.m_unit, params, "periodic-effects-period", false, 0) > 0)
					DefinitionEffects(result, params, "periodic-", "hit_direct");
				if (GetParamArray(player.m_unit, params, "team-effects", false) !is null || GetParamDictionary(player.m_unit, params, "team-effect", false) !is null)
					result.Omit("friendly beam effects excluded", true);
				if (type == "Skills::ShootChargedBeam" && (GetParamArray(player.m_unit, params, "stop-effects", false) !is null || GetParamDictionary(player.m_unit, params, "stop-effect", false) !is null))
					result.Omit("beam stop effects excluded", true);
				result.Omit("beam intensity depends on buildup and previous hits", true);
			}
			else if (type == "Skills::Explode" || type == "Skills::Charge")
			{
				DefinitionEffects(result, params, "", type == "Skills::Explode" ? "hit_explosion" : "hit_direct");
				if (type == "Skills::Charge")
				{
					DefinitionEffects(result, params, "hit-", "hit_direct");
					result.Omit("charge collision and finish effects are not fully included", true);
				}
				else
					result.Omit("explosion intensity depends on distance", true);
			}
			else if (type == "Skills::PlayerSkillDirectional" || type == "Skills::PlayerSkillPosition" || type == "Skills::PlayerSkillAutomatic" || type == "Skills::PlayerSkillDirectionalChannelling" || type == "Skills::PlayerSkillDirectionalCharged" || type == "Skills::PlayerSkillDirectionalChargedMove" || type == "Skills::PlayerSkillLeap" || type == "HWPFirearmsSnipe" || type == "HWPFirearmsSnipeRecoil")
			{
				if (type == "Skills::PlayerSkillLeap")
				{
					DefinitionEffects(result, params, "land-", "hit_direct");
					result.Omit("landing application requires a successful leap and eligible target; range and control effects excluded", true);
				}
				if (type == "HWPFirearmsSnipe" || type == "HWPFirearmsSnipeRecoil")
					result.Omit("full-intensity projectile application; later hits and critical effects depend on state", true);
				dictionary actions;
				for (int i = int(params.length()) - 1; i >= 0; i--)
				{
					if (params[i] is null) continue;
					auto data = GetParamDictionary(player.m_unit, params[i], "actions", false);
					if (data is null) continue;
					auto keys = data.GetDictionaryKeys();
					for (uint j = 0; j < keys.length(); j++)
					{
						if (result.visited >= 128) { result.Omit("action dictionary limit"); break; }
						result.visited++;
						actions.set(keys[j], @data.GetDictionaryEntry(keys[j]));
					}
				}
				auto timeline = GetParamArray(player.m_unit, params, "timeline", false);
				if (timeline is null && type != "Skills::PlayerSkillLeap") result.Omit("missing timeline");
				else if (timeline !is null) for (uint i = 0; i < timeline.length(); i += 2)
				{
					if (result.visited >= 128) { result.Omit("timeline traversal limit"); break; }
					if (i + 1 >= timeline.length() || timeline[i + 1] is null || timeline[i + 1].GetType() != SValueType::String)
					{ result.Omit("invalid timeline reference"); break; }
					SValue@ data;
					actions.get(timeline[i + 1].GetString(), @data);
					DefinitionAction(result, data, 0);
				}
				if (type == "Skills::PlayerSkillDirectionalChannelling" || type == "Skills::PlayerSkillDirectionalCharged" || type == "Skills::PlayerSkillDirectionalChargedMove")
					result.Omit("hold, release or looping branches depend on casting", true);
				if (GetParamArray(player.m_unit, params, "conditionals", false) !is null)
					result.Omit("skill conditionals depend on game state", true);
			}
			else result.Omit(type == "Skills::SpawnUnit" || type == "Skills::PassiveSummonSkill" ? "summon behavior depends on spawned unit" : "unrecognized skill class: " + type, type == "Skills::SpawnUnit" || type == "Skills::PassiveSummonSkill");
			player.m_currSkillData = previous;
			return result;
		}

		string DefinitionDamageText(PlayerSkillDef@ definition, int level, PlayerRecord@ record)
		{
			auto result = DefinitionPreview(definition, level, record);
			string text;
			for (uint i = 0; i < result.damage.length(); i++)
				text += Resources::GetString(".hwp.impacttips." + result.labels[i], {{"damage", formatThousands(result.damage[i], true)}}) + "\n";
			if (!result.damage.isEmpty()) text += Text("definition_scope") + "\n";
			if (result.partial || result.damage.isEmpty())
				text += Resources::GetString(".hwp.impacttips.definition_reason", {{"classification", result.classification}, {"reason", result.reason}}) + "\n";
			return text;
		}

		string WeaponDamageText(Item::Item@ item, PlayerRecord@ record)
		{
			auto equipment = cast<Equipment::Item>(item);
			if (equipment is null || equipment.baseItem is null)
				return "";
			auto slot = equipment.GetSlot();
			if (slot != Equipment::Slot::MainHand && slot != Equipment::Slot::OffHand && slot != Equipment::Slot::TwoHanded)
				return "";
			int physical = 0, fire = 0, ice = 0, lightning = 0, poison = 0, pure = 0;
			bool found = false;
			float intensity = equipment.GetModifierIntensity();
			for (uint i = 0; i < equipment.baseItem.modifiers.length(); i++)
			{
				auto modifier = equipment.baseItem.modifiers[i];
				if (Reflect::GetTypeName(modifier) != "DamageAdd")
					continue;
				auto damage = cast<Modifiers::DamageAdd>(modifier);
				if (damage is null)
					continue;
				found = true;
				physical += Modifiers::lerp(damage.m_PhysicalDamage, intensity);
				fire += Modifiers::lerp(damage.m_FireDamage, intensity);
				ice += Modifiers::lerp(damage.m_IceDamage, intensity);
				lightning += Modifiers::lerp(damage.m_LightningDamage, intensity);
				poison += Modifiers::lerp(damage.m_PoisonDamage, intensity);
				pure += Modifiers::lerp(damage.m_PureDamage, intensity);
			}
			if (!found)
				return Text("weapon_unknown") + "\n";
			return Resources::GetString(".hwp.impacttips.weapon_base", {{"physical", physical}, {"fire", fire}, {"ice", ice}, {"lightning", lightning}, {"poison", poison}, {"pure", pure}}) + "\n" + Text("weapon_scope") + "\n";
		}
	}
}
