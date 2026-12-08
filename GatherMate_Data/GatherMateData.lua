-- nearby check yes/no? slowdown may be an isue if someone leaves the mod enabled and always replace node
local GatherMateData = LibStub("AceAddon-3.0"):NewAddon("GatherMate_Data")
local GatherMate = LibStub("AceAddon-3.0"):GetAddon("GatherMate")

local bcZones = { -- GatherMate zone IDs (Constants.lua zone_data)
	[7] = true,  -- Azuremyst Isle
	[15] = true, -- Blade's Edge Mountains
	[18] = true, -- Shattrath City
	[21] = true, -- Nagrand
	[22] = true, -- Terokkar Forest
	[23] = true, -- Eversong Woods
	[24] = true, -- Silvermoon City
	[33] = true, -- The Exodar
	[40] = true, -- Hellfire Peninsula
	[47] = true, -- Shadowmoon Valley
	[51] = true, -- Bloodmyst Isle
	[56] = true, -- Netherstorm
	[57] = true, -- Ghostlands
	[58] = true, -- Zangarmarsh
	[65] = true, -- Isle of Quel'Danas (was 61, which is Searing Gorge)
}
local wrathZones = {
	[66] = true,
	[67] = true,
	[68] = true,
	[69] = true,
	[70] = true,
	[71] = true,
	[72] = true,
	[73] = true,
	[74] = true,
	[75] = true,
	[76] = true,
	[77] = true,
	[78] = true,
	[79] = true,
	[80] = true,
}

function GatherMateData:PerformMerge(dbs,style, zoneFilter)
	local filter = nil
	if zoneFilter and type(zoneFilter) == "string" then
		if zoneFilter == "TBC" then
			filter = bcZones
		elseif zoneFilter == "WRATH" then
			filter = wrathZones
		end
	elseif zoneFilter then
		filter = bcZones
	end
	if dbs["Mines"]    then self:MergeMines(style ~= "Merge",filter) end
	if dbs["Herbs"]    then self:MergeHerbs(style ~= "Merge",filter) end
	if dbs["Gases"]    then self:MergeGases(style ~= "Merge",filter) end
	if dbs["Fish"]     then self:MergeFish(style ~= "Merge",filter) end
	if dbs["Treasure"] then self:MergeTreasure(style ~= "Merge",filter) end
	self:CleanupImportData()
	GatherMate:SendMessage("GatherMateDataImport")
	--GatherMate:CleanupDB()
end
--[[
	Overwrite: empty the database before importing. With an expansion filter only that
	expansion's zones are emptied, so the other expansions' nodes are kept.
]]
local function clearForImport(nodeType, zoneFilter)
	if not zoneFilter then
		GatherMate:ClearDB(nodeType)
		return
	end
	if GatherMate.db.profile.dbLocks[nodeType] then return end -- same lock check as ClearDB
	local db = GatherMate.gmdbs[nodeType]
	local extra = GatherMateExtraDB and GatherMateExtraDB[nodeType]
	for zoneID in pairs(zoneFilter) do
		db[zoneID] = nil
		if extra then extra[zoneID] = nil end
	end
end

-- Insert mining data
function GatherMateData:MergeMines(clear,zoneFilter)
	if clear then clearForImport("Mining", zoneFilter) end
	for zoneID, node_table in pairs(GatherMateDataMineDB) do
		if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
			for coord, nodeID in pairs(node_table) do
				GatherMate:InjectNode(zoneID,coord,"Mining", nodeID)
			end
		end
	end
	if GatherMateDataMineExtraDB then
		for zoneID, node_table in pairs(GatherMateDataMineExtraDB) do
			if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
				for coord, extras in pairs(node_table) do
					GatherMate:InjectExtraNodes("Mining", zoneID, coord, extras)
				end
			end
		end
	end
end

-- herbs
function GatherMateData:MergeHerbs(clear,zoneFilter)
	if clear then clearForImport("Herb Gathering", zoneFilter) end
	for zoneID, node_table in pairs(GatherMateDataHerbDB) do
		if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
			for coord, nodeID in pairs(node_table) do
				GatherMate:InjectNode(zoneID,coord,"Herb Gathering", nodeID)
			end
		end
	end
	if GatherMateDataHerbExtraDB then
		for zoneID, node_table in pairs(GatherMateDataHerbExtraDB) do
			if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
				for coord, extras in pairs(node_table) do
					GatherMate:InjectExtraNodes("Herb Gathering", zoneID, coord, extras)
				end
			end
		end
	end
end

-- gases
function GatherMateData:MergeGases(clear,zoneFilter)
	if clear then clearForImport("Extract Gas", zoneFilter) end
	for zoneID, node_table in pairs(GatherMateDataGasDB) do
		if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
			for coord, nodeID in pairs(node_table) do
				GatherMate:InjectNode(zoneID,coord,"Extract Gas", nodeID)
			end
		end
	end
end

-- fish
function GatherMateData:MergeFish(clear,zoneFilter)
	if clear then clearForImport("Fishing", zoneFilter) end
	for zoneID, node_table in pairs(GatherMateDataFishDB) do
		if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
			for coord, nodeID in pairs(node_table) do
				GatherMate:InjectNode(zoneID,coord,"Fishing", nodeID)
			end
		end
	end
end
function GatherMateData:MergeTreasure(clear,zoneFilter)
	if clear then clearForImport("Treasure", zoneFilter) end
	for zoneID, node_table in pairs(GatherMateDataTreasureDB) do
		if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
			for coord, nodeID in pairs(node_table) do
				GatherMate:InjectNode(zoneID,coord,"Treasure", nodeID)
			end
		end
	end
	if GatherMateDataTreasureExtraDB then
		for zoneID, node_table in pairs(GatherMateDataTreasureExtraDB) do
			if zoneFilter and zoneFilter[zoneID] or not zoneFilter then
				for coord, extras in pairs(node_table) do
					GatherMate:InjectExtraNodes("Treasure", zoneID, coord, extras)
				end
			end
		end
	end
end


function GatherMateData:CleanupImportData()
	GatherMateDataHerbDB = nil
	GatherMateDataMineDB = nil
	GatherMateDataGasDB = nil
	GatherMateDataFishDB = nil
	GatherMateDataTreasureDB = nil
	GatherMateDataHerbExtraDB = nil
	GatherMateDataMineExtraDB = nil
	GatherMateDataTreasureExtraDB = nil
end
