namespace GameLabImpactCoverage
{
	uint count;
	uint visits;
	bool truncated;
	const uint LIMIT = 10000;
	const uint MAX_DEPTH = 16;

	string Quote(const string &in value)
	{
		string result = "\"";
		for (uint i = 0; i < value.length(); i++)
		{
			uint8 c = value[i];
			if (c == 34) result += "\\\"";
			else if (c == 92) result += "\\\\";
			else if (c < 32) result += "?";
			else result += value.substr(i, 1);
		}
		return result + "\"";
	}

	string Link(Item::ItemSkillDef@ def)
	{
		return def is null ? "" : def.m_id;
	}

	void Entry(const string &in kind, const string &in id, const string &in parent,
		int rank, int type, const string &in links, bool conditional,
		const string &in classification, const string &in reason, bool partial, int packets, int visited)
	{
		if (count >= LIMIT || id.length() > 512 || parent.length() > 512 || links.length() > 4096 || reason.length() > 1024 || classification.length() > 64)
		{
			truncated = true;
			return;
		}
		count++;
		print("[impactcoverage] {\"event\":\"entry\",\"kind\":" + Quote(kind)
			+ ",\"id\":" + Quote(id) + ",\"parent\":" + Quote(parent)
			+ ",\"rank\":" + rank + ",\"type\":" + type + ",\"links\":" + links
			+ ",\"conditional\":" + (conditional ? "true" : "false")
			+ ",\"classification\":" + Quote(classification) + ",\"reason\":" + Quote(reason)
			+ ",\"partial\":" + (partial ? "true" : "false") + ",\"packets\":" + packets + ",\"visited\":" + visited + "}");
	}

	void Metadata(const string &in kind, const string &in id, const string &in parent,
		int type, const string &in links, bool conditional, const string &in reason)
	{
		Entry(kind, id, parent, 0, type, links, conditional, "unavailable", reason, false, 0, 0);
	}

	void Skill(PlayerSkillDef@ def, const string &in parent, const string &in kind, PlayerRecord@ record, uint depth)
	{
		if (truncated) return;
		if (depth > MAX_DEPTH || visits >= LIMIT || count >= LIMIT) { truncated = true; return; }
		visits++;
		if (def is null) { truncated = true; return; }
		for (uint rank = 0; rank < def.m_levelParams.length() && !truncated; rank++)
		{
			if (count >= LIMIT) { truncated = true; break; }
			auto preview = HWP::ImpactTips::DefinitionPreview(def, int(rank + 1), record);
			if (preview is null) { truncated = true; continue; }
			Entry(kind, def.m_id, parent, int(rank + 1), int(def.m_type), "[]", false,
				preview.classification, preview.reason, preview.partial, int(preview.damage.length()), int(preview.visited));
		}
		if (def.m_levelParams.length() == 0)
			Metadata(kind, def.m_id, parent, int(def.m_type), "[]", false, "definition has no loaded ranks");
		for (uint i = 0; i < def.m_modSkills.length() && !truncated; i++)
			Skill(def.m_modSkills[i], parent + "/m" + i, "modifier_skill", record, depth + 1);
	}

	void Export(array<string>@ args)
	{
		auto record = GetLocalPlayerRecord();
		if (record is null || cast<PlayerBase>(record.actor) is null)
		{
			HWP::Commands::Reply("impactcoverage FAIL: live local player required; no export emitted");
			return;
		}
		count = 0;
		visits = 0;
		truncated = false;
		print("[impactcoverage] {\"event\":\"begin\",\"schema\":2,\"scope\":\"active stack loaded class, item skill, base and unique equipment registries; class and library player skill ranks and modifiers; previews use live local player and owned modifiers\"}");
		for (uint i = 0; i < PlayerClass::Instances.length() && !truncated; i++)
		{
			auto def = PlayerClass::Instances[i];
			Metadata("class", def.m_id, "", 0, "[]", def.m_conditionals !is null, "class registry metadata only");
			for (uint j = 0; j < def.m_skillDefs.length() && !truncated; j++) Skill(def.m_skillDefs[j], "class:" + def.m_id.length() + ":" + def.m_id + "/s" + j, "class_skill", record, 0);
		}
		for (uint i = 0; i < Item::ItemSkillDef::Instances.length() && !truncated; i++)
		{
			auto def = Item::ItemSkillDef::Instances[i];
			Metadata("item_skill", def.m_id, "", int(def.m_type), "[]", def.m_conditionals !is null, "item skill metadata only; non-library skills lack PlayerSkillDef forecast");
			if (def.m_plrSkill !is null) Skill(def.m_plrSkill, "item:" + def.m_id.length() + ":" + def.m_id, "item_player_skill", record, 0);
		}
		for (uint i = 0; i < Equipment::BaseItem::Instances.length() && !truncated; i++)
		{
			auto def = Equipment::BaseItem::Instances[i];
			string links = "[" + Quote(Link(def.skill)) + "," + Quote(Link(def.skill2)) + "," + Quote(Link(def.skillEpic)) + "," + Quote(Link(def.skill2Epic)) + "]";
			Metadata("base_equipment", def.m_id, "", int(def.slot), links, def.m_conditionals !is null, "base equipment only; no weapon or linked skill forecast");
		}
		for (uint i = 0; i < Equipment::UniqueEquipment::Instances.length() && !truncated; i++)
		{
			auto def = Equipment::UniqueEquipment::Instances[i];
			string links = "[" + Quote(Link(def.m_skill)) + "," + Quote(Link(def.m_skill2)) + "]";
			Metadata("unique_equipment", def.m_id, "", int(def.m_slot), links, false, "unique equipment metadata only; no weapon or linked skill forecast");
		}
		print("[impactcoverage] {\"event\":\"end\",\"count\":" + count + ",\"truncated\":" + (truncated ? "true" : "false") + "}");
		HWP::Commands::Reply(truncated ? "impactcoverage export truncated; see game log" : "impactcoverage export complete; see game log");
	}

	void Init()
	{
		HWP::Commands::Register("impactcoverage", ": export loaded definition inventory", HWP::Commands::Handler(GameLabImpactCoverage::Export));
	}
}
