/////////////////////////////////////////
// © 2010-2020 D3luX - D3luX-Gaming    //
//    All rights reserved    		   //
/////////////////////////////////////////
// This material may not be  		   //
//   reproduced, displayed,  		   //
//  modified or distributed  		   //
// without the express prior 		   //
// written permission of the 		   //
//   the copyright holder.  		   //
//		D3luX-Gaming.com   			   //
/////////////////////////////////////////

local PLUGIN = {}

PLUGIN.Name = "Default Writer"
PLUGIN.Author = "D3luX"
PLUGIN.Date = "15th March 2011"
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = false
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2
PLUGIN.Gamemodes = {}

if (!SERVER) then return end

// Everybody's rank is saved here, in garrysmod/data
local FILENAME = "ass_rankings.json"

function PLUGIN.AddToLog(PLAYER, ACL, ACTION) end

function PLUGIN.SaveRankings()

	local toSave = {}

	for steamID, ranking in pairs(ASS_GetRankingTable()) do

		// Bots, and players in single player, share one ID between all of them
		local realID = string.match(steamID, "^STEAM_%d:%d:%d+$") && steamID != "STEAM_0:0:0"

		// Most players are guests, and there's nothing to remember about those
		local isGuest = (ranking.Rank or ASS_LVL_GUEST) == ASS_LVL_GUEST && table.IsEmpty(ranking.PluginValues or {})

		if (realID && !isGuest) then
			toSave[steamID] = ranking
		end

	end

	file.Write( FILENAME, util.TableToJSON(toSave, true) )

end

local function LoadSavedRankings()

	if (!file.Exists(FILENAME, "DATA")) then return {} end

	// No size limit, and leave the SteamIDs as they are
	local saved = util.JSONToTable( file.Read(FILENAME, "DATA") or "", true, true )

	if (!saved) then
		// The next save would overwrite it, so move it out of the way
		local backup = "ass_rankings_broken_" .. os.time() .. ".json"
		file.Rename( FILENAME, backup )
		ErrorNoHalt( "[ASSmod] data/" .. FILENAME .. " isn't valid JSON, so nobody has a rank. It's been renamed to " .. backup .. "\n" )
		return {}
	end

	// It's a text file that people will edit by hand
	for steamID, ranking in pairs(saved) do
		if (istable(ranking)) then
			ranking.Rank = tonumber(ranking.Rank) or ASS_LVL_GUEST
			ranking.PluginValues = istable(ranking.PluginValues) and ranking.PluginValues or {}
		else
			saved[steamID] = nil
		end
	end

	return saved

end

// The groups in WebFiles/admin.txt. Division Leaders (12) have no ASSmod rank.
local userGroupToAccess = {}

userGroupToAccess[6] = ASS_LVL_SERVER_OWNER
userGroupToAccess[11] = ASS_LVL_SUPER_ADMIN
userGroupToAccess[15] = ASS_LVL_SUPER_ADMIN
userGroupToAccess[13] = ASS_LVL_ADMIN
userGroupToAccess[14] = ASS_LVL_DIAMOND
userGroupToAccess[16] = ASS_LVL_GOLD
userGroupToAccess[17] = ASS_LVL_BRONZE

local function manageAdminCreation (body, len, headers, code)

	if (code != 200) then
		Msg("Couldn't get the administrators list (HTTP " .. tostring(code) .. ")\n")
		return
	end

	local listed = {}

	for line in string.gmatch(body, "[^\r\n]+") do
		local steamID, group = string.match(line, "^%s*(STEAM_%d:%d:%d+)%s+(%d+)")

		if (steamID) then
			listed[steamID] = userGroupToAccess[tonumber(group)]
		end
	end

	// More likely to be an error page than everybody losing their rank at once
	if (table.IsEmpty(listed)) then
		Msg("The administrators list is empty, ignoring it.\n")
		return
	end

	Msg("Building administrators table...\n")

	local rt = ASS_GetRankingTable()

	// FromList is the rank that this list gave to somebody, so that it can be taken away again.
	// Ranks that were given out on the server itself are left alone.
	for steamID, ranking in pairs(rt) do
		if (ranking.FromList && !listed[steamID]) then
			if (ranking.Rank == ranking.FromList) then ranking.Rank = ASS_LVL_GUEST end
			ranking.FromList = nil
		end
	end

	for steamID, rank in pairs(listed) do
		rt[steamID] = rt[steamID] or { Rank = ASS_LVL_GUEST, Name = "", PluginValues = {} }

		local ranking = rt[steamID]

		if (ranking.Rank > rank || ranking.Rank == ranking.FromList) then
			ranking.Rank = rank
			ranking.FromList = rank
		end
	end

	for _, each in player.Iterator() do
		local ranking = rt[each:SteamID()]

		if (ranking && ranking.Rank != each:GetLevel() && each:GetLevel() != ASS_LVL_TEMPADMIN && !each:IsListenServerHost()) then
			each:InitLevel()
		end
	end

	ASS_SaveRankings()

end

function PLUGIN.SearchForAdmins ( )

	local url = ASS_Config["admin_list_url"]
	if (!url || url == "") then return end

	Msg("Searching for administrators...\n")

	http.Fetch(url, manageAdminCreation, function(err) Msg("Couldn't get the administrators list (" .. tostring(err) .. ")\n") end)

end
timer.Create("SearchAdmins", 300, 0, PLUGIN.SearchForAdmins)

function PLUGIN.LoadRankings ( )

	local rankings = LoadSavedRankings()
	ASS_SetRankingTable(rankings)

	// HTTP isn't available yet while the server is still starting
	timer.Simple(5, PLUGIN.SearchForAdmins)

	if (!game.IsDedicated()) then return end

	for steamID, ranking in pairs(rankings) do
		if (ranking.Rank == ASS_LVL_SERVER_OWNER) then return end
	end

	Msg("[ASSmod] This server has no owner yet. Join it, then type this in the server's console: ASS_GiveOwnership <your name>\n")

end

ASS_RegisterPlugin(PLUGIN)
