namespace HWP
{
	namespace ImpactTips
	{
		bool ReadBuffDamage(HitDamagePreview@ result, SValue@ effect, const string &in label, int depth)
		{
			if (result is null || effect is null || effect.GetType() != SValueType::Dictionary)
				return false;
			auto unit = result.player.m_unit;
			string type = GetParamString(unit, effect, "class", false);
			if (type != "ApplyBuff")
				return false;
			if (depth > 4 || result.visited >= 128)
			{
				result.Omit("buff traversal limit", true);
				return true;
			}
			result.visited++;
			if (GetParamBool(unit, effect, "target-self", false, false))
			{
				result.Omit("self-target buff damage is not an enemy packet", true);
				return true;
			}
			if (GetParamFloat(unit, effect, "chance", false, 1.0f) <= 0.0f)
			{ result.Omit("buff application chance is zero", true); return true; }
			string path = GetParamString(unit, effect, "buff", false);
			if (path.isEmpty()) { result.Omit("missing buff definition", true); return true; }
			auto buff = Resources::GetSValue(path);
			if (buff is null || buff.GetType() != SValueType::Dictionary)
			{ result.Omit("missing buff definition: " + path, true); return true; }
			UnitPtr noOwner;
			int duration = GetParamInt(unit, effect, "duration", false, -1);
			if (duration < 0)
				duration = GetParamInt(noOwner, buff, "duration", false, 1000);
			if (duration <= 0) { result.Omit("buff duration is not positive", true); return true; }
			auto tick = GetParamDictionary(noOwner, buff, "tick", false);
			if (tick is null || GetParamInt(noOwner, tick, "freq", false, 0) <= 0)
			{ result.Omit("buff has no enabled periodic tick", true); return true; }
			auto entries = GetParamArray(noOwner, tick, "effects", false);
			if (entries is null)
			{
				auto single = GetParamDictionary(noOwner, tick, "effect", false);
				if (single is null) { result.Omit("buff tick effects missing", true); return true; }
				@entries = array<SValue@>();
				entries.insertLast(single);
			}
			bool foundDamage = false;
			for (uint i = 0; i < entries.length(); i++)
			{
				if (result.visited >= 128) { result.Omit("buff traversal limit", true); return true; }
				result.visited++;
				auto entry = entries[i];
				if (entry is null || entry.GetType() != SValueType::Dictionary)
				{ result.Omit("unsupported buff tick entry", true); return true; }
				auto keys = entry.GetDictionaryKeys();
				auto cls = entry.GetDictionaryEntry("class");
				if (cls is null && keys.length() == 1 && keys[0] == "enemy-dmg")
				{
					auto enemy = entry.GetDictionaryEntry("enemy-dmg");
					if (enemy !is null && enemy.GetType() == SValueType::Float && enemy.GetFloat() == 1.0f)
						continue;
				}
				if (cls is null || cls.GetType() != SValueType::String || cls.GetString() != "Damage")
				{ result.Omit("buff tick has conditional or nonliteral damage effect", true); return true; }
				foundDamage = true;
				for (uint j = 0; j < keys.length(); j++)
				{
					if (result.visited >= 128) { result.Omit("buff traversal limit", true); return true; }
					result.visited++;
					string key = keys[j];
					auto value = entry.GetDictionaryEntry(key);
					if (key == "class") continue;
					if (key == "physical" || key == "fire" || key == "ice" || key == "lightning" || key == "poison" || key == "pure")
					{
						if (value !is null && value.GetType() == SValueType::Integer && value.GetInteger() >= 0) continue;
					}
					else if (key == "can-kill" || key == "melee" || key == "true-strike" || key == "dot" || key == "shield-blockable")
					{
						if (value !is null && value.GetType() == SValueType::Boolean) continue;
					}
					result.Omit("buff tick damage has unsupported or bound parameter: " + key, true);
					return true;
				}
			}
			if (!foundDamage) { result.Omit("buff tick has no fixed damage", true); return true; }
			result.Omit("fresh buff full-intensity single tick; duration, defenses, refresh, stacks and procs excluded", true);
			result.RawEffectEntries(entries, "hit_tick", depth + 1);
			return true;
		}

		bool ReadLiveBuffDamage(HitDamagePreview@ result, IEffect@ effect, int depth = 0)
		{
			if (result is null || effect is null || Reflect::GetTypeName(effect) != "ApplyBuff")
				return false;
			auto applied = cast<ApplyBuff>(effect);
			if (applied is null) return false;
			if (depth > 8 || result.visited >= 128)
			{ result.Omit("buff traversal limit", true); return true; }
			result.visited++;
			if (applied.m_targetSelf)
			{ result.Omit("self-target buff damage is not an enemy packet", true); return true; }
			if (applied.m_chance <= 0.0f)
			{ result.Omit("buff application chance is zero", true); return true; }
			if (applied.m_weaponInfo != result.sourceId)
			{ result.Omit("buff weapon source differs from preview source", true); return true; }
			auto buff = applied.m_buff;
			if (buff is null) { result.Omit("missing buff definition", true); return true; }
			int duration = applied.m_duration >= 0 ? applied.m_duration : buff.m_duration;
			if (duration <= 0) { result.Omit("buff duration is not positive", true); return true; }
			if (buff.m_tickFreq <= 0 || buff.m_tickEffects is null)
			{ result.Omit("buff has no enabled periodic tick", true); return true; }
			result.Omit("fresh buff full-intensity single tick if it occurs; duration, defenses, refresh, stacks and procs excluded", true);
			result.Effects(buff.m_tickEffects, "hit_tick", depth + 1);
			return true;
		}
	}
}
