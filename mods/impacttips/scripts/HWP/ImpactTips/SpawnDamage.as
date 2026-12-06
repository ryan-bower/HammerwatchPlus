namespace HWP
{
	namespace ImpactTips
	{
		bool ReadKnownSpawn(HitDamagePreview@ result, SValue@ spawn, int depth)
		{
			auto unit = result.player.m_unit;
			string path = GetParamString(unit, spawn, "unit", false);
			if (path != "players/wizard/units/meteor.unit"
				&& path != "players/wizard/units/meteor_burning.unit")
				return false;
			if (depth > 4) { result.Omit("effect nesting limit"); return true; }
			if (result.visited >= 128) { result.Omit("spawn traversal limit"); return true; }
			result.visited++;
			result.Omit("delayed meteor explosion depends on spawning and eligible targets", true);
			if (path == "players/wizard/units/meteor_burning.unit")
				result.Omit("additional spawned burning area damage excluded", true);
			if (GetParamArray(unit, spawn, "units", false) !is null)
			{ result.Omit("random spawned unit selection excluded", true); return true; }
			auto producer = Resources::GetUnitProducer(path);
			if (producer is null) { result.Omit("missing meteor producer"); return true; }
			auto params = producer.GetBehaviorParams();
			if (params is null) { result.Omit("missing meteor parameters"); return true; }
			auto actions = GetParamArray(unit, params, "actions", false);
			if (actions is null) { result.Omit("missing meteor actions"); return true; }
			for (uint i = 0; i < actions.length(); i++)
			{
				if (depth + 1 > 4) { result.Omit("effect nesting limit"); break; }
				if (result.visited >= 128) { result.Omit("spawn traversal limit"); break; }
				result.visited++;
				auto action = actions[i];
				if (action is null) { result.Omit("missing meteor action"); continue; }
				string type = GetParamString(unit, action, "class", false);
				if (type.isEmpty()) { result.Omit("meteor action modifier excluded", true); break; }
				if (type == "PlaySound") continue;
				if (type != "Explode") { result.Omit("unsupported meteor action: " + type, true); continue; }
				if (GetParamBool(unit, action, "split-effect-intensity", false, false))
				{ result.Omit("split explosion intensity excluded", true); continue; }
				if (GetParamBool(unit, action, "hit-self", false, false) || GetParamBool(unit, action, "hit-same-team", false, false)
					|| !GetParamBool(unit, action, "hit-different-team", false, true)
					|| !GetParamString(unit, action, "team-override", false).isEmpty())
				{ result.Omit("meteor explosion target filter excluded", true); continue; }
				if (GetParamFloat(unit, action, "dist-scaling", false, 3.0f) < 500.0f)
					result.Omit("explosion intensity depends on distance", true);
				auto entries = GetParamArray(unit, action, "effects", false);
				if (entries is null)
				{
					auto single = GetParamDictionary(unit, action, "effect", false);
					if (single is null) continue;
					@entries = array<SValue@>();
					entries.insertLast(single);
				}
				result.RawEffectEntries(entries, "hit_explosion", depth + 2);
			}
			return true;
		}
	}
}
