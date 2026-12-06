namespace HWP
{
	namespace ImpactTips
	{
		// The caller must have installed the requested Blink rank's bind context.
		bool ReadCustomAction(HitDamagePreview@ result, SValue@ params, const string &in type, int depth)
		{
			if (type != "HWPSpecsBlink")
				return false;
			if (result.sourceId != HashString("hwp_sor_blink") || result.sourceType != PlayerSkillType::Spell)
			{
				result.Omit("Blink bind context is not the Blink skill", true);
				return true;
			}
			result.Omit("Blink requested-rank projection, local owner only; target availability and previous-spell recast excluded", true);
			if (params is null || depth > 4)
			{
				result.Omit("missing Blink parameters or effect nesting limit");
				return true;
			}
			float damage = 25.0f;
			auto bind = result.player.FetchData("bl-dmg");
			if (bind !is null && bind.GetType() == SValueType::Integer)
				damage = float(bind.GetInteger());
			else if (bind !is null && bind.GetType() == SValueType::Float)
				damage = bind.GetFloat();
			else if (bind !is null)
			{
				result.Omit("invalid Blink damage bind", true);
				return true;
			}
			float intensity = damage / 100.0f;
			if (!(intensity >= 0.0f && intensity <= 1.0f))
			{
				result.Omit("Blink intensity outside supported range", true);
				return true;
			}
			auto entries = GetParamArray(result.player.m_unit, params, "hit-effects", false);
			if (entries is null)
			{
				auto single = GetParamDictionary(result.player.m_unit, params, "hit-effect", false);
				if (single is null)
				{
					result.Omit("missing Blink hit effects");
					return true;
				}
				@entries = array<SValue@>();
				entries.insertLast(single);
			}
			result.RawEffectEntries(entries, "hit_direct", depth, intensity);
			return true;
		}

		bool ReadCustomLiveAction(HitDamagePreview@ result, IAction@ action)
		{
			auto wrapper = cast<ActionEffectWrapper>(action);
			if (wrapper is null || wrapper.m_effect is null || Reflect::GetTypeName(wrapper.m_effect) != "HWPSpecsBlink")
				return false;
			result.Omit("Blink live child effects unavailable; previous-spell recast excluded", true);
			return true;
		}
	}
}
