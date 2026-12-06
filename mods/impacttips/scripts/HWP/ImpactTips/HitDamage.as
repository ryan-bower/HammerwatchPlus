namespace HWP
{
	namespace ImpactTips
	{
		class HitDamagePreview
		{
			PlayerBase@ player;
			Skills::Skill@ skill;
			PlayerSkillType sourceType;
			uint sourceId;
			float sourceMultiplier = 1.0f;
			array<int64> damage;
			array<string> labels;
			bool partial;
			uint visited;
			string classification = "unknown";
			string reason = "unrecognized action or effect";

			HitDamagePreview(PlayerBase@ owner, Skills::Skill@ source)
			{
				@player = owner;
				@skill = source;
				sourceType = source.m_type;
				sourceId = source.m_skillId;
				sourceMultiplier = source.m_modDamageMul;
			}

			HitDamagePreview(PlayerBase@ owner, PlayerSkillType type, uint id, float multiplier)
			{
				@player = owner;
				sourceType = type;
				sourceId = id;
				sourceMultiplier = multiplier;
			}

			void Omit(const string &in why, bool conditional = false)
			{
				if (partial && reason != why && reason.length() < 240)
					reason += "; " + why;
				else if (!partial)
					reason = why;
				partial = true;
				if (classification != "damage")
					classification = conditional ? "conditional" : "unknown";
			}

			// PlayerBase.DamageActor's target-independent, non-critical terms only.
			// Do not call DamageActor: it rolls RNG and triggers hit/crit modifiers.
			int64 Scale(DamageInfo@ info)
			{
				auto stats = player.m_record.currStats;
				float mul = player.m_buffs.DamageMul() * stats.DamageMul * sourceMultiplier;
				if (sourceType == PlayerSkillType::MainHand || sourceType == PlayerSkillType::OffHand)
					mul *= (Tweak::DamagePowerDivisor + stats.AttackPower) / Tweak::DamagePowerDivisor;
				else if (sourceType == PlayerSkillType::Spell || sourceType == PlayerSkillType::Mod || sourceType == PlayerSkillType::Combo)
					mul *= (Tweak::DamagePowerDivisor + stats.SpellPower) / Tweak::DamagePowerDivisor;
				return int64(damage_round(info.PhysicalDamage * mul * stats.PhysicalDamageMul))
					+ damage_round(info.FireDamage * mul * stats.FireDamageMul)
					+ damage_round(info.IceDamage * mul * stats.IceDamageMul)
					+ damage_round(info.LightningDamage * mul * stats.LightningDamageMul)
					+ damage_round(info.PoisonDamage * mul * stats.PoisonDamageMul)
					+ damage_round(info.PureDamage * mul * stats.PureDamageMul);
			}

			bool Fill(DamageEffect@ effect, DamageInfo@ info, int depth = 0, float intensity = 1.0f)
			{
				if (effect is null || depth > 8 || visited >= 128)
					return false;
				visited++;
				string type = Reflect::GetTypeName(effect);
				// Unknown subclasses may depend on a target or mutate state in FillDamage.
				if (type != "Damage" && type != "PlayerDamage" && type != "StatBasedDamage" && type != "DamagePenetration")
					return false;
				effect.FillDamage(player, null, info, intensity);
				for (uint i = 0; i < effect.m_merged.length(); i++)
					if (!Fill(effect.m_merged[i], info, depth + 1, intensity))
						return false;
				return true;
			}

			void Packet(DamageEffect@ effect, const string &in label, float intensity = 1.0f)
			{
				if (!(intensity >= 0 && intensity <= 1))
				{
					Omit("application intensity outside supported range", true);
					return;
				}
				if (damage.length() >= 12)
				{
					Omit("damage output limit");
					return;
				}
				DamageInfo info(player, sourceId);
				if (!Fill(effect, info, 0, intensity))
				{
					Omit("target-dependent or unsupported damage", true);
					return;
				}
				int64 value = Scale(info);
				classification = "damage";
				if (!partial)
					reason = "per application, before defenses";
				string key = effect.m_dot ? "hit_tick" : label;
				if (value <= 0)
					return;
				for (uint i = 0; i < damage.length(); i++)
					if (damage[i] == value && labels[i] == key)
						return;
				damage.insertLast(value);
				labels.insertLast(key);
			}

			void Effects(EffectList@ list, const string &in label, int depth = 0)
			{
				if (depth > 8) { Omit("effect nesting limit"); return; }
				if (list is null) { Omit("missing effect list"); return; }
				if (list.m_enemyDmg != 1) { Omit("enemy damage multiplier excluded", true); return; }
				for (uint i = 0; i < list.m_effects.length(); i++)
				{
					if (visited >= 128) { Omit("effect traversal limit"); break; }
					visited++;
					auto entry = list.m_effects[i];
					if (entry.m_effectMod !is null)
					{
						auto mod = entry.m_effectMod;
						if (mod.m_onlyActors && mod.m_setRot <= -1000 && mod.m_addRot == 0 &&
							mod.m_pos.x == 0 && mod.m_pos.y == 0 && mod.m_posRotated.x == 0 && mod.m_posRotated.y == 0 &&
							mod.m_intensitySet.x <= -100 && mod.m_intensityMul.x == 1 && mod.m_intensityMul.y == 1 &&
							!mod.m_targetSelf && !mod.m_targetSelfOwner && !mod.m_posSelf && !mod.m_condTargetSelf &&
							mod.m_selfDmg <= -100 && mod.m_teamDmg <= -100 && mod.m_enemyDmg <= -100 &&
							mod.m_weaponInfo == 0 && mod.m_conditionals is null)
						{
							Omit("effect requires an eligible actor target", true);
							continue;
						}
						Omit("effect modifier changes targeting, intensity or conditions", true);
						break;
					}
					if (ReadLiveBuffDamage(this, entry.m_effect, depth))
						continue;
					auto effect = cast<DamageEffect>(entry.m_effect);
					auto explosion = cast<Explode>(entry.m_effect);
					if (effect !is null)
						Packet(effect, label);
					else if (explosion !is null && Reflect::GetTypeName(entry.m_effect) == "Explode" && !explosion.m_splitEffectIntensity)
					{
						// Effect lists may nest; share the global budget across the traversal.
						if (visited >= 128) { Omit("effect traversal limit"); break; }
						Effects(explosion.m_effectList, "hit_explosion", depth + 1);
						Omit("explosion intensity depends on position or targets", true);
					}
					else if (entry.m_effect !is null)
						Omit("unrecognized effect");
				}
			}

			void RawEffects(SValue@ params, const string &in prefix, const string &in label, int depth, float intensity = 1.0f)
			{
				if (params is null) { Omit("missing effect parameters"); return; }
				if (depth > 4)
				{
					Omit("effect nesting limit");
					return;
				}
				auto unit = player.m_unit;
				auto entries = GetParamArray(unit, params, prefix + "effects", false);
				if (entries is null)
				{
					auto single = GetParamDictionary(unit, params, prefix + "effect", false);
					if (single is null)
						return;
					@entries = array<SValue@>();
					entries.insertLast(single);
				}
				RawEffectEntries(entries, label, depth, intensity);
			}

			void RawEffectEntries(array<SValue@>@ entries, const string &in label, int depth, float intensity = 1.0f)
			{
				if (entries is null) { Omit("missing effect entries"); return; }
				if (depth > 4) { Omit("effect nesting limit"); return; }
				auto unit = player.m_unit;
				array<DamageEffect@> packets;
				array<bool> invalid;
				uint mergeStart = 0;
				bool unknownMerge = false;
				for (uint i = 0; i < entries.length(); i++)
				{
					if (visited >= 128) { Omit("effect traversal limit"); break; }
					visited++;
					auto data = entries[i];
					if (data is null) { Omit("missing effect parameters"); continue; }
					string type = GetParamString(unit, data, "class", false);
					if (type.isEmpty())
					{
						if (data !is null && data.GetType() == SValueType::Dictionary)
						{
							auto keys = data.GetDictionaryKeys();
							auto onlyActors = data.GetDictionaryEntry("only-actors");
							if (keys.length() == 1 && keys[0] == "only-actors" && onlyActors !is null &&
								onlyActors.GetType() == SValueType::Boolean && onlyActors.GetBoolean())
							{
								mergeStart = packets.length();
								unknownMerge = false;
								Omit("effect requires an eligible actor target", true);
								continue;
							}
							auto enemyDmg = data.GetDictionaryEntry("enemy-dmg");
							if (keys.length() == 1 && keys[0] == "enemy-dmg" && enemyDmg !is null
								&& enemyDmg.GetType() == SValueType::Float && enemyDmg.GetFloat() == 1.0f)
							{
								mergeStart = packets.length();
								unknownMerge = false;
								continue;
							}
						}
						Omit("effect modifier changes targeting, intensity or conditions", true);
						break;
					}
					DamageEffect@ effect;
					if (type == "Damage")
						@effect = Damage(unit, data);
					else if (type == "PlayerDamage")
						@effect = PlayerDamage(unit, data);
					else if (type == "StatBasedDamage")
						@effect = StatBasedDamage(unit, data);
					else if (type == "DamagePenetration")
						@effect = DamagePenetration(unit, data);
					else if (type == "Explode")
					{
						if (!GetParamBool(unit, data, "split-effect-intensity", false, false))
							RawEffects(data, "", "hit_explosion", depth + 1, intensity);
						Omit("explosion intensity depends on position or targets", true);
					}
					else if (type == "Heal" || type == "PlaySound")
					{
						if (classification == "unknown" && !partial)
						{
							classification = "no_direct_damage";
							reason = "recognized healing or sound effect";
						}
					}
					else if (type == "SpawnUnit")
					{
						if (intensity != 1.0f)
							Omit("spawned application intensity excluded", true);
						else if (!ReadKnownSpawn(this, data, depth + 1))
							KnownTrap(data, depth + 1);
					}
					else if (type == "ApplyBuff")
					{
						if (intensity != 1.0f)
							Omit("non-full-intensity buff application excluded", true);
						else if (!ReadBuffDamage(this, data, label, depth + 1))
							Omit("unsupported buff application", true);
					}
					else if (type == "SpawnEffect" || type == "PlayParticleEffect" || type == "SpawnSelfEffect"
						|| type == "ApplyBuffList" || type == "AddStacks"
						|| type == "ShootBolt" || type == "HitscanRandomEnemy" || type == "ShootRandomEnemy"
						|| type == "WorldTimeDelayedEvent" || type == "EffectFilter")
						Omit("indirect or conditional effect excluded: " + type, true);
					else
					{
						// An unsupported effect may merge with any damage in this segment.
						unknownMerge = true;
						for (uint j = mergeStart; j < invalid.length(); j++)
							invalid[j] = true;
						if (type == "HPBasedDamage" || type == "HPBasedDamageTagged")
							Omit("target health or spawned unit behavior is required", true);
						else
							Omit("unrecognized effect: " + type);
					}
					if (effect is null)
						continue;
					if (packets.length() >= 12) { Omit("damage merge limit"); break; }
					bool merged = false;
					for (int j = int(packets.length()) - 1; j >= int(mergeStart) && !merged; j--)
						merged = packets[j].TryMerge(effect);
					if (!merged)
					{
						packets.insertLast(effect);
						invalid.insertLast(unknownMerge);
					}
				}
				for (uint i = 0; i < packets.length(); i++)
					if (!invalid[i])
						Packet(packets[i], label, intensity);
			}

			void KnownTrap(SValue@ spawn, int depth)
			{
				if (depth > 4) { Omit("effect nesting limit"); return; }
				if (visited >= 128) { Omit("trap traversal limit"); return; }
				visited++;
				auto unit = player.m_unit;
				string path = GetParamString(unit, spawn, "unit", false);
				if (path.isEmpty()) { Omit("missing spawned unit path"); return; }
				if (path != "players/ranger/units/bear_trap.unit" && path != "players/ranger/units/bear_trap_ice.unit")
				{ Omit("unsupported spawned unit: " + path, true); return; }
				Omit("trap trigger and explosion intensity depend on targets and distance", true);
				auto producer = Resources::GetUnitProducer(path);
				if (producer is null) { Omit("missing trap producer"); return; }
				auto params = producer.GetBehaviorParams();
				if (params is null) { Omit("missing trap parameters"); return; }
				auto skills = GetParamArray(unit, params, "skills", false);
				if (skills is null) { Omit("missing trap skills"); return; }
				for (uint i = 0; i < skills.length(); i++)
				{
					if (depth + 1 > 4) { Omit("effect nesting limit"); return; }
					if (visited >= 128) { Omit("trap traversal limit"); return; }
					visited++;
					auto data = skills[i];
					if (data is null) { Omit("missing trap skill"); continue; }
					string type = GetParamString(unit, data, "class", false);
					if (type != "CompositeActorTriggeredSkill" || GetParamString(unit, data, "trigger", false) != "OnDeath")
					{ Omit("unsupported trap skill or trigger: " + type, true); continue; }
					if (GetParamArray(unit, data, "effects", false) !is null || GetParamDictionary(unit, data, "effect", false) !is null)
						Omit("trap skill effects excluded", true);
					auto actions = GetParamArray(unit, data, "actions", false);
					if (actions is null) { Omit("missing trap actions"); continue; }
					for (uint j = 0; j < actions.length(); j++)
					{
						if (depth + 2 > 4) { Omit("effect nesting limit"); return; }
						if (visited >= 128) { Omit("trap traversal limit"); return; }
						visited++;
						auto action = actions[j];
						if (action is null) { Omit("missing trap action"); continue; }
						string actionType = GetParamString(unit, action, "class", false);
						if (actionType.isEmpty()) { Omit("trap action modifier excluded", true); break; }
						if (actionType == "Explode")
						{
							if (!GetParamBool(unit, action, "split-effect-intensity", false, false))
								RawEffects(action, "", "hit_explosion", depth + 3);
							else Omit("split explosion intensity excluded", true);
						}
						else if (actionType != "PlaySound" && actionType != "SpawnEffect")
							Omit("unsupported trap action: " + actionType, true);
					}
				}
			}

			void Projectile(UnitProducer@ producer)
			{
				if (producer is null) { Omit("missing projectile producer"); return; }
				auto params = producer.GetBehaviorParams();
				if (params is null) { Omit("missing projectile parameters"); return; }
				RawEffects(params, "hit-", "hit_projectile", 0);
				RawEffects(params, "destroyed-", "hit_destroyed", 0);
				// Bounce/periodic projectile effects are separate applications, never cast totals.
				auto mods = GetParamArray(player.m_unit, params, "modifiers", false);
				for (uint i = 0; mods !is null && i < mods.length(); i++)
				{
					if (visited >= 128) { Omit("effect traversal limit"); break; }
					visited++;
					RawEffects(mods[i], "", "hit_projectile_effect", 0);
				}
				Omit("projectile applications depend on trajectory and targets", true);
			}

			void Actions(ActionList@ list)
			{
				if (list is null)
					return;
				for (uint i = 0; i < list.m_actions.length(); i++)
				{
					if (visited >= 128) { Omit("action traversal limit"); break; }
					visited++;
					auto entry = list.m_actions[i];
					if (entry.m_actionMod !is null)
					{
						Omit("action modifier changes targeting, intensity or conditions", true);
						break;
					}
					auto melee = cast<MeleeSwing>(entry.m_action);
					auto hitscan = cast<Hitscan>(entry.m_action);
					auto spread = cast<HitscanSpread>(entry.m_action);
					auto projectile = cast<ShootProjectile>(entry.m_action);
					auto nova = cast<Nova>(entry.m_action);
					auto explosion = cast<Explode>(entry.m_action);
					auto wrapper = cast<ActionEffectWrapper>(entry.m_action);
					auto chain = cast<ChainAction>(entry.m_action);
					string type = Reflect::GetTypeName(entry.m_action);
					if (ReadCustomLiveAction(this, entry.m_action))
						continue;
					if (wrapper !is null && ReadLiveBuffDamage(this, wrapper.m_effect, 0))
						continue;
					if (melee !is null && type == "MeleeSwing")
						Effects(melee.m_effectList, "hit_direct");
					else if (hitscan !is null && type == "Hitscan")
						Effects(hitscan.m_shooter.m_hitEffects, "hit_direct");
					else if (spread !is null && (type == "HitscanSpread" || type == "HitscanFan" || type == "HitscanSpreadFan"))
						Effects(spread.m_effectList, "hit_direct");
					else if (projectile !is null && (type == "ShootProjectile" || type == "ShootProjectileFan" || type == "ShootProjectileWalkSpread" || type == "ShootProjectilesExpr"))
						Projectile(projectile.m_projectile);
					else if (nova !is null && type == "Nova")
						Projectile(nova.m_projectile);
					else if (explosion !is null && type == "Explode" && !explosion.m_splitEffectIntensity)
						Effects(explosion.m_effectList, "hit_explosion");
					else if (wrapper !is null && type == "ActionEffectWrapper" && cast<DamageEffect>(wrapper.m_effect) !is null)
						Packet(cast<DamageEffect>(wrapper.m_effect), "hit_direct");
					else if (chain !is null && type == "ChainAction")
					{
						for (uint j = 0; j < chain.m_links.length(); j++)
						{
							if (visited >= 128) { Omit("chain traversal limit"); break; }
							visited++;
							auto link = chain.m_links[j];
							if (link is null) { Omit("missing chain link"); continue; }
							if (link.m_intensityMul != 1.0f) { Omit("chain intensity differs from full intensity", true); break; }
							string linkType = Reflect::GetTypeName(link);
							auto ray = cast<ChainActionHitscanLink>(link);
							auto area = cast<ChainActionAreaCircleLink>(link);
							if (ray !is null && (linkType == "ChainActionHitscanLink" || linkType == "ChainActionHitscanFanLink"))
							{
								Effects(ray.m_hitEffects, "hit_direct");
								if (ray.m_missEffects !is null && !ray.m_missEffects.m_effects.isEmpty())
									Omit("miss effects depend on missing a target", true);
							}
							else if (area !is null && linkType == "ChainActionAreaCircleLink")
								Effects(area.m_effectList, "hit_direct");
							else Omit("unrecognized chain link: " + linkType);
						}
						Omit("chain applications depend on previous hits", true);
					}
					else
						Omit("unrecognized action: " + type);
				}
			}

			void Read()
			{
				// Bound projectile parameters use the same fetch context as skill loading.
				// Restore it before returning so inspection cannot affect another tooltip.
				array<SValue@> previous = player.m_currSkillData;
				player.PrepareSkillFetchData(skill.m_skillId);
				auto timeline = cast<Skills::PlayerSkill>(skill);
				auto projectile = cast<Skills::ShootProjectile>(skill);
				auto explosion = cast<Skills::Explode>(skill);
				auto charge = cast<Skills::Charge>(skill);
				auto beam = cast<Skills::ShootBeam>(skill);
				auto chargedBeam = cast<Skills::ShootChargedBeam>(skill);
				auto orbs = cast<Skills::CelestialOrbs>(skill);
				auto leap = cast<Skills::PlayerSkillLeap>(skill);
				if (timeline !is null)
				{
					Omit("action availability depends on timeline and casting", true);
					for (uint i = 0; i < timeline.m_actions.length(); i++)
					{
						if (visited >= 128) { Omit("action traversal limit"); break; }
						visited++;
						Actions(timeline.m_actions[i].actions);
					}
					if (leap !is null && Reflect::GetTypeName(skill) == "Skills::PlayerSkillLeap")
					{
						Effects(leap.m_landEffects, "hit_explosion", 0);
						Omit("landing application requires a successful leap and eligible target; range and control effects excluded", true);
					}
					if (beam !is null && Reflect::GetTypeName(skill) == "Skills::ShootBeam")
					{
						Effects(beam.m_effectList, "hit_direct");
						if (beam.m_effectPeriod > 0)
							Effects(beam.m_effectListPeriodic, "hit_direct");
						if (beam.m_effectListTeam !is null && !beam.m_effectListTeam.m_effects.isEmpty())
							Omit("friendly beam effects excluded", true);
						Omit("beam intensity depends on buildup and previous hits", true);
					}
					if (chargedBeam !is null && Reflect::GetTypeName(skill) == "Skills::ShootChargedBeam")
					{
						Effects(chargedBeam.m_effectList, "hit_direct");
						if (chargedBeam.m_effectPeriod > 0)
							Effects(chargedBeam.m_effectListPeriodic, "hit_direct");
						if (chargedBeam.m_effectListStop !is null && !chargedBeam.m_effectListStop.m_effects.isEmpty())
							Omit("beam stop effects excluded", true);
						Omit("beam intensity depends on buildup and previous hits", true);
					}
				}
				else if (orbs !is null && Reflect::GetTypeName(skill) == "Skills::CelestialOrbs")
				{
					Effects(orbs.m_effectList, "hit_direct");
					Omit("full-intensity orb application; targets and timing vary, and passive modifiers may trigger effects", true);
				}
				else if (projectile !is null)
					Projectile(projectile.m_projectile);
				else if (explosion !is null)
				{
					Effects(explosion.m_effectList, "hit_explosion");
					Omit("explosion intensity depends on distance", true);
				}
				else if (charge !is null)
				{
					Effects(charge.m_effects, "hit_direct");
					Omit("charge collision and finish effects are not fully included", true);
				}
				player.m_currSkillData = previous;
			}
		}

		string HitDamageText(Skills::Skill@ skill, PlayerRecord@ record)
		{
			if (record is null)
				return "";
			auto player = cast<PlayerBase>(record.actor);
			if (player is null || skill is null)
				return "";
			HitDamagePreview preview(player, skill);
			preview.Read();
			if (preview.damage.isEmpty())
				return Text("hit_unavailable") + "\n";
			string text;
			for (uint i = 0; i < preview.damage.length(); i++)
				text += Resources::GetString(".hwp.impacttips." + preview.labels[i],
					{{"damage", formatThousands(preview.damage[i], true)}}) + "\n";
			text += Text("hit_scope") + "\n";
			if (preview.partial)
				text += Text("hit_partial") + "\n";
			return text;
		}
	}
}
