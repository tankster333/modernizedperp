local PLUGIN = {}

PLUGIN.Name = "Gatekeeper"
PLUGIN.Author = "RedMist"
PLUGIN.Date = "15th March 2011"
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = false
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2
PLUGIN.Gamemodes = {}

if (!SERVER) then return end

-- Database provided by PERP.DB (MySQLOO v9 / SQLite)
-- The gatekeeper module is replaced by Garry's Mod's own CheckPassword hook

// GM:Initialize sets the real values of these
GAMEMODE.numPlayers = GAMEMODE.numPlayers or game.MaxPlayers()
GAMEMODE.ReservedSlots = GAMEMODE.ReservedSlots or 0

// Older versions locked the server with this password when the gatekeeper module was missing
if (GetConVar("sv_password"):GetString() == "nogate") then
	RunConsoleCommand("sv_password", "")
end

// log IPs
local function logIPs ( user )
	if (!IsValid(user) || user:IsBot()) then return end

	local steamID = user:SteamID()
	local ipAddress = string.Explode(":", user:IPAddress())[1]
	local name = user:Nick()
	local uniqueID = user:UniqueID()
	local curTime = os.time()

	user.playerJoinTime = CurTime()

	// MySQL and SQLite each have their own way to insert or update a row in one go, so do it in two
	PERP.DB.Prepare("SELECT `steamid` FROM `ip_intel` WHERE `steamid`=?", { steamID }, function ( res, ok )
		if (!ok) then return end

		if (res[1]) then
			PERP.DB.Prepare("UPDATE `ip_intel` SET `ip`=?, `name`=?, `last_seen`=?, `num_seen`=`num_seen`+1 WHERE `steamid`=?",
				{ ipAddress, name, curTime, steamID })
		else
			PERP.DB.Prepare("INSERT INTO `ip_intel` (`steamid`, `ip`, `name`, `first_seen`, `last_seen`, `num_seen`, `unique_id`, `rp_name`, `play_time`) VALUES (?, ?, ?, ?, ?, 1, ?, '', 0)",
				{ steamID, ipAddress, name, curTime, curTime, uniqueID })
		end
	end)
end
hook.Add("PlayerInitialSpawn", "logIPs", logIPs)

local function saveNewPlayTime ( user )
	if (!IsValid(user) || !user.playerJoinTime) then return end

	local addedPlayTime = math.floor(CurTime() - user.playerJoinTime)
	user.playerJoinTime = CurTime()

	PERP.DB.Prepare("UPDATE `ip_intel` SET `play_time`=`play_time`+? WHERE `steamid`=?", { addedPlayTime, user:SteamID() })
end
hook.Add("PlayerDisconnected", "saveNewPlayTime", saveNewPlayTime)

local serverBlacklists = {};

local function timeLeftText ( endTime )
	local timeLeft = endTime - os.time()

	if (timeLeft >= 86400) then return math.ceil(timeLeft / 86400) .. " Days" end
	if (timeLeft >= 3600) then return math.ceil(timeLeft / 3600) .. " Hours" end
	if (timeLeft >= 60) then return math.ceil(timeLeft / 60) .. " Minutes" end

	return timeLeft .. " Seconds"
end

// Returns the message to show to somebody who isn't allowed on the server, or nil if they are
local function whyBanned ( steamID )
	local unbanTime = ASS_GetBan(steamID)

	if (unbanTime == 0) then return "You are permanently banned from Underscore Gaming." end
	if (unbanTime) then return "Banned. Lifted In: " .. timeLeftText(unbanTime) end

	local blacklistTime = GAMEMODE.IsSerious && serverBlacklists[steamID]

	if (blacklistTime == 0) then return "You are permanently blacklisted from Serious." end
	if (blacklistTime && blacklistTime > os.time()) then return "Blacklisted from Serious. Lifted In: " .. timeLeftText(blacklistTime) end
end

local function hasReservedSlot ( steamID )
	local ranking = ASS_GetRankingTable()[steamID]
	return ranking && ranking.Rank && ranking.Rank < ASS_LVL_ADMIN
end

// Returning nothing lets the game go on to check the server's password
local function manageIncomingConnections ( steamID64, IP, serverPassword, clientPassword, Name )
	// We don't wanna mess with this if it's single player, or the host of a listen server.
	if (game.SinglePlayer() || IP == "loopback") then return end

	local SteamID = util.SteamIDFrom64(steamID64 or "")

	Msg(tostring(Name) .. " [" .. tostring(IP) .. "] joined with steamID " .. tostring(SteamID) .. ".\n")

	// If they don't have steamids block them, as they may be trying to bypass the ban system.
	if (!ASS_IsLan() && (!SteamID || SteamID == "" || SteamID == "STEAM_0:0:0")) then
		return false, "SteamID Error."
	end

	local banned = whyBanned(SteamID)
	if (banned) then return false, banned end

	// Make sure we're not overloaded. Count the people who are still loading as well.
	local numPlayers = player.GetCount() + player.GetCountConnecting()

	if (numPlayers >= GAMEMODE.numPlayers - GAMEMODE.ReservedSlots && !hasReservedSlot(SteamID)) then
		if (numPlayers >= GAMEMODE.numPlayers) then
			return false, "Server: Currently Maxed."
		end
		return false, "Server: Reserved Slots."
	end
end
hook.Add("CheckPassword", "manageIncomingConnections", manageIncomingConnections)

// Check again once Steam has confirmed who they are
local function manageAuthedPlayer ( ply, steamID )
	Msg("Player Authed: " .. steamID .. "\n")

	if (!IsValid(ply) || ply:IsBot() || ply:IsListenServerHost()) then return end

	local banned = whyBanned(steamID)
	if (banned) then ply:Kick(banned) end
end
hook.Add("PlayerAuthed", "Authed", manageAuthedPlayer)

// The blacklists of a player look like "a,123;b,456;", and b is the one for the serious server
local function manageBlacklistCreation ( res, ok )
	if (!ok) then return end

	serverBlacklists = {};

	for _, row in ipairs(res) do
		for _, chunk in ipairs(string.Explode(";", row[2] or "")) do
			local parts = string.Explode(",", chunk);

			if (#parts == 2 && parts[1] == 'b') then
				serverBlacklists[row[1]] = tonumber(parts[2]);
			end
		end
	end
end

local function refreshBlacklists ( )
	if (!GAMEMODE.IsSerious) then return end

	PERP.DB.Query("SELECT `steamid`, `blacklists` FROM `perp_users` WHERE `blacklists` LIKE '%b,%'", manageBlacklistCreation)
end
timer.Create("ASS_RefreshBlacklists", 30, 0, refreshBlacklists)
timer.Simple(2, refreshBlacklists)

concommand.Add("perp_rebuild_lists", function ( ply )
	if (!ply:IsSuperAdmin()) then return end

	ASS_RefreshBans()
	refreshBlacklists()
end);

ASS_RegisterPlugin(PLUGIN)

// SLog
// Logs the engine commands that players run. It needs the slog binary module, which has to
// be installed separately. Without it, none of this does anything.
if (!game.IsDedicated() || !util.IsBinaryModuleInstalled("slog")) then return end

require("slog");

local SLOGKicked = {
	"net_showevents",
	"~initnetworking",
}

local SLOGBlocked = {
	"dump_hooks",
	"se fail",
	"soundscape_flush",
	"hammer_update_entity",
	"physics_constraints",
	"physics_debug_entity",
	"physics_select",
	"physics_budget",
	"sv_soundemitter_flush",
	"rr_reloadresponsesystems",
	"sv_soundemitter_filecheck",
	"sv_soundscape_printdebuginfo",
	"dumpentityfactories",
	"dump_globals",
	"dump_entity_sizes",
	"dumpeventqueue",
	"dbghist_addline",
	"dbghist_dump",
	"groundlist",
	"report_simthinklist",
	"report_entities",
	"server_game_time"
};

local DontShow = {
	"headcrab",
	"say",
	"sf_",
	"~sf_",
	"bhop_",
	"setpassword",
	"linkaccount",
	"cnc",
	"dr_",
	"st_",
	"rp_",
	"rs_",
	"wire_",
	"gms_",
	"status",
	"kill",
	"myinfo",
	"phys_swap",
	"+ass_menu",
	"-ass_menu",
	"explode",
	"suitzoom",
	"feign_death",
	"gm_showhelp",
	"gm_showteam",
	"gm_showspare1",
	"gm_showspare2",
	"+gm_special",
	"-gm_special",
	"vban",
	"vmodenable",
	"se auth",
	"ulib_cl_ready",
	"noclip",
	"kill",
	"undo",
	"jukebox",
	"debugplayer",
	"gmod_undo",
	"pt",
	"net_graph",
	"se",
	"pe_",
};

local logPush = {};
local function pushLogReal ( steamID )
	if (!logPush[steamID]) then return; end

	local folder = "slog/" .. string.len(string.Explode(":", steamID)[3]);

	file.CreateDir(folder);
	file.Append(folder .. "/" .. string.gsub(steamID, ":", "_") .. ".txt", table.concat(logPush[steamID]));

	logPush[steamID] = nil;
end

local function PushLog ( steamID, message )
	logPush[steamID] = logPush[steamID] or {};
	table.insert(logPush[steamID], message);

	timer.Create("slog_log_" .. steamID, 30, 1, function ( ) pushLogReal(steamID) end);
end


function Cmd_RecvCommand ( Name, Buffer )
	local Ply = false
	for k,v in player.Iterator() do
		if(v:GetName() == Name) then
			Ply = v
			break
		end
	end

	local Return = false
	local StringMessage = false
	local BlockedMessage = false
	local Trimed = string.Trim(Buffer)
	local Buffer = string.lower(Trimed)

	if(!Ply) then
		return string.find(Buffer, "say", 1, true) != nil
	end

	if (string.find(string.sub(Buffer, 1, 4), "perp")) then return false end

	for k,v in ipairs(DontShow) do
		if(string.sub(Buffer, 1, #v) == v) then return false end
	end

	for k,v in ipairs(SLOGBlocked) do
		if(string.find(Buffer, v, 1, true)) then
			Return = true
			BlockedMessage = true
			StringMessage = "#Found Blocked Command: "..string.format("%s (%s) Ran: %s\n", Ply:Nick(), Ply:SteamID(), Trimed)
		end
	end

	for k,v in ipairs(SLOGKicked) do
		if(string.find(Buffer, v, 1, true)) then
			Return = true
			BlockedMessage = true
			StringMessage = "#Found AutoKick Command: "..string.format("%s (%s) Ran: %s\n", Ply:Nick(), Ply:SteamID(), Trimed)

			Ply:Kick("Use of banned console command");
		end
	end

	if (!BlockedMessage) then
		StringMessage = "#"..string.format("[%s] %s (%s) Ran: %s\n", os.date("%c"), Ply:Nick(), Ply:SteamID(), Trimed)
	end

	PushLog(Ply:SteamID(), StringMessage);

	Ply.NumCommandsAdded = (Ply.NumCommandsAdded or 0) + 1;

	timer.Simple(1, function ( ) if (IsValid(Ply)) then Ply.NumCommandsAdded = Ply.NumCommandsAdded - 1; end end);

	if (Ply.NumCommandsAdded >= 20 && !Ply.SlogBanned) then
		Ply.SlogBanned = true;
		Ply:PERPBan(24, "Attempted Exploitation");
	end

	if(string.find(Buffer, "lua_run_cl", 1, true)) then
		Ply:ChatPrint("You have a malicious bind! Type 'key_findbinding lua_run_cl' in console and rebind those keys or go to Game Menu->Options->Keyboard->Use Defaults")
		return Return
	end

	for k,v in player.Iterator() do
		if(v:IsAdmin()) then
			v:PrintMessage(BlockedMessage and HUD_PRINTTALK or HUD_PRINTCONSOLE, StringMessage)
		end
	end

	return Return
end
