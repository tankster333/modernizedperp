

AddCSLuaFile("autorun/ass.lua")
AddCSLuaFile("ass_shared.lua")
AddCSLuaFile("ass_client.lua")

AddCSLuaFile("vgui/dcountdownlist.lua")
AddCSLuaFile("vgui/dcountdownpanel.lua")
AddCSLuaFile("vgui/dnoticepanel.lua")
AddCSLuaFile("vgui/dprogresspanel.lua")
AddCSLuaFile("vgui/dsinglechoicedialog.lua")
AddCSLuaFile("vgui/dtextentrydialog.lua")

include("ass_shared.lua")
include("ass_cmd.lua")
include("ass_res.lua")

// SERVER LOGGING STUFF

ASS_NewLogLevel("ASS_ACL_JOIN_QUIT")
ASS_NewLogLevel("ASS_ACL_SPEECH")
ASS_NewLogLevel("ASS_ACL_BAN_KICK")
ASS_NewLogLevel("ASS_ACL_RCON")
ASS_NewLogLevel("ASS_ACL_PROMOTE")
ASS_NewLogLevel("ASS_ACL_ADMINSPEECH")

local ActiveNotices = {}
local PlayerRankings = {}
local ChatLogFilter = { ASS_ACL_JOIN_QUIT, ASS_ACL_SPEECH }

function ASS_IsLan()	return !game.SinglePlayer() && GetConVar("sv_lan"):GetBool()	end

// When a console command is run on a dedicated server, the PLAYER argument is a
// NULL ENTITY. We setup this meta table so that the IsAdmin etc commands still work
// and return the appropriate level.

local CONSOLE = FindMetaTable("Entity")
function CONSOLE:IsOwner()		return !self:IsValid()	end
function CONSOLE:IsSuperAdmin()		return !self:IsValid()	end
function CONSOLE:IsAdmin()		return !self:IsValid()	end
function CONSOLE:IsTempAdmin()		return !self:IsValid()	end
function CONSOLE:IsPremium()		return !self:IsValid()	end
function CONSOLE:IsDiamond()		return !self:IsValid()	end
function CONSOLE:IsGold()		return !self:IsValid()	end
function CONSOLE:IsSilver()		return !self:IsValid()	end
function CONSOLE:IsBronze()		return !self:IsValid()	end
function CONSOLE:IsGuest()		return self:IsValid()	end
function CONSOLE:IsUnwanted()		return self:IsValid()	end
function CONSOLE:GetLevel()		if (!self:IsValid()) then return ASS_LVL_SERVER_OWNER else return ASS_LVL_GUEST end end
function CONSOLE:HasLevel(n)		return self:GetLevel() <= n	end
function CONSOLE:IsBetterOrSame(PL2)	return self:GetLevel() <= PL2:GetLevel()	end
function CONSOLE:GetTAExpiry(n)		if (!self:IsValid()) then return 0		end end
function CONSOLE:AssId()		if (!self:IsValid()) then return "CONSOLE"	end end
function CONSOLE:SteamID()		if (!self:IsValid()) then return "CONSOLE"	end end
function CONSOLE:IPAddress()		if (!self:IsValid()) then return "CONSOLE"	end end
function CONSOLE:InitLevel()					end
function CONSOLE:SetUnBanTime()					end
function CONSOLE:SetLevel(RANK)					end
function CONSOLE:SetAssAttribute(NAME,VAL)			end
function CONSOLE:GetAssAttribute(NAME, TYPE, DEFAULT)		end
function CONSOLE:SetTAExpiry(TIME)				end
function CONSOLE:Hurt(AMT)					end
function CONSOLE:Nick()			if (!self:IsValid()) then return "Console"	end end
function CONSOLE:PrintMessage(LOC, MSG)		if (LOC == HUD_PRINTCONSOLE || LOC == HUD_PRINTNOTIFY) then Msg(MSG) end end
function CONSOLE:ChatPrint(MSG)				end

local PLAYER = FindMetaTable("Player")

function PLAYER:InitLevel()

	local ranking = PlayerRankings[ self:AssId() ]
	local rank = ranking and ranking.Rank or ASS_LVL_GUEST

	// Don't hand out a rank until Steam has confirmed that this really is that player
	if (rank < ASS_LVL_GUEST && !ASS_IsLan() && !self:IsBot() && !self:IsFullyAuthenticated()) then
		self:SetNWInt("ASS_isAdmin", ASS_LVL_GUEST )
		ASS_MessagePlayer(self, "Steam hasn't confirmed your SteamID, so you didn't get your " .. LevelToString(rank) .. " access. Restart Steam and rejoin.")
		return
	end

	self:SetLevel(rank)

end

function PLAYER:SetUnBanTime( TM )
	local ID = self:AssId()
	if (!PlayerRankings[ID]) then return end
	PlayerRankings[ ID ].UnbanTime = TM
end

function PLAYER:SetLevel( RANK )
	self:SetNWInt("ASS_isAdmin", RANK )

	local ID = self:AssId()

	PlayerRankings[ ID ] = PlayerRankings[ ID ] or { Rank = ASS_LVL_GUEST }
	PlayerRankings[ ID ].Name = self:Nick()
	PlayerRankings[ ID ].PluginValues = PlayerRankings[ ID ].PluginValues or {}

	// Temp admin only lasts for this visit, so the rank to go back to stays on file
	if (RANK != ASS_LVL_TEMPADMIN) then
		PlayerRankings[ ID ].Rank = RANK
	end

	ASS_Debug( self:Nick() .. " given level " .. self:GetLevel() .. "\n")

	ASS_RunPluginFunction( "RankingChanged", nil, self )
end

function PLAYER:SetAssAttribute(NAME, VALUE)
	if (!isstring(NAME)) then Msg("SetAssAttribute error - Name invalid\n") return end
	if (!isstring(VALUE) && !isnumber(VALUE) && !isbool(VALUE) && VALUE != nil) then Msg("SetAssAttribute error - Value invalid\n") return end

	NAME = string.lower(NAME)

	local ID = self:AssId()
	if (!PlayerRankings[ ID ]) then
		self:SetLevel(ASS_LVL_GUEST)
	end
	if (!PlayerRankings[ ID ].PluginValues) then
		PlayerRankings[ ID ].PluginValues = {}
	end
	PlayerRankings[ ID ].PluginValues[NAME] = VALUE

	ASS_SaveRankings()
end

function PLAYER:GetAssAttribute(NAME, TYPE, DEFAULT)
	if (!isstring(NAME)) then  Msg("GetAssAttribute error - Name invalid\n") return DEFAULT end

	local convertFunc = nil
	if (TYPE == "string") then	convertFunc = tostring
	elseif (TYPE == "number") then	convertFunc = tonumber
	elseif (TYPE == "boolean") then	convertFunc = tobool
	else
		Msg("GetAssAttribute error - Type invalid\n")
		return DEFAULT
	end

	NAME = string.lower(NAME)

	local ranking = PlayerRankings[ self:AssId() ]
	if (!ranking || !ranking.PluginValues || ranking.PluginValues[NAME] == nil) then
		return convertFunc(DEFAULT)
	end

	local result = convertFunc(ranking.PluginValues[NAME])
	if (result == nil) then
		return convertFunc(DEFAULT)
	else
		return result
	end
end

function PLAYER:SetTAExpiry(TIME)
	self:SetNWFloat("ASS_tempAdminExpiry", TIME)
end

function PLAYER:Hurt(HEALTH)
	local newHealth = self:Health() - HEALTH
	if (newHealth <= 0) then
		self:SetHealth(0)
		self:Kill()
	else
		self:SetHealth(newHealth)
	end
end

// SERVER ONLY
function ASS_TellAdmins( PLAYER, ACL, ACTION )

	if (table.HasValue(ChatLogFilter, ACL)) then return end

	for _, pl in player.Iterator() do

		if (pl:IsTempAdmin()) then

			pl:ChatPrint( PLAYER:Nick() .. ": " .. ACTION )

		end

	end

end

function ASS_GetRankingTable()
	return PlayerRankings
end

function ASS_SetRankingTable(rt)
	PlayerRankings = rt
end

function ASS_LogAction( PLAYER, ACL, ACTION )
	Msg( PLAYER:Nick() .. " -> " .. ACTION .. "\n")

	if (tobool( ASS_Config["tell_admins_what_happened"] )) then
		ASS_TellAdmins(PLAYER, ACL, ACTION)
	end

	ASS_RunPluginFunction("AddToLog", nil, PLAYER, ACL, ACTION)
end

function ASS_LoadRankings()
	ASS_RunPluginFunction("LoadRankings")
end

function ASS_SaveRankings()
	ASS_RunPluginFunction("SaveRankings")
end

// Garry's Mod has its own kickid2 and banid2 commands, which know nothing about ASSmod's
// access levels or ban list. This runs from Initialize so that it replaces them.
local function OverrideGmodAdminCommands()

	// kickid2 <userid> [reason]
	concommand.Add( "kickid2", function( pl, cmd, args )
		local target = Player( tonumber(args[1]) or -1 )
		if (IsValid(target)) then
			ASS_KickPlayer( pl, target, table.concat(args, " ", 2) )
		end
	end )

	// banid2 <minutes> <userid>
	concommand.Add( "banid2", function( pl, cmd, args )
		local target = Player( tonumber(args[2]) or -1 )
		if (IsValid(target)) then
			ASS_BanPlayer( pl, target, tonumber(args[1]), "" )
		end
	end )

end

function ASS_Initialize()

	ASS_InitResources()
	ASS_LoadPlugins()
	ASS_LoadRankings()
	OverrideGmodAdminCommands()

	for k,v in pairs(ASS_Config["fixed_notices"]) do
		ASS_AddNamedNotice( ASS_GenerateFixedNoticeName(v.text, v.duration), v.text or "", tonumber(v.duration) or 10)
	end

end

function ASS_PlayerInitialSpawn( PLAYER )

	PLAYER:SetNWString("ASS_UniqueID", PLAYER:UniqueID())

	ASS_LogAction( PLAYER, ASS_ACL_JOIN_QUIT, "connected")

	if (game.SinglePlayer() || PLAYER:IsListenServerHost()) then

		PLAYER:SetLevel(ASS_LVL_SERVER_OWNER)
		ASS_SaveRankings();

	else

		PLAYER:InitLevel()

	end

	for k,v in ipairs(ActiveNotices) do
		ASS_SendNotice(PLAYER, v.Name, v.Text, v.Duration)
	end

	if (player.GetCount() <= 2 && !PLAYER:IsTempAdmin() && tobool(ASS_Config["demomode"]) ) then

		local TempAdminTime = (tonumber(ASS_Config["demomode_ta_time"]) or 1) *60
		PLAYER:SetLevel( ASS_LVL_TEMPADMIN )
		PLAYER:SetTAExpiry( CurTime() + TempAdminTime )

		ASS_NamedCountdown( PLAYER, "TempAdmin", "Temp Admin Expires in", TempAdminTime )
		ASS_SaveRankings();

		ASS_MessagePlayer( PLAYER, "Welcome to the ASSMod demo. Congratulations - you've been granted temporary admin")
		ASS_MessagePlayer( PLAYER, "Bind a key to +ASS_Menu to see the admin-menu (I recommend x):")
		ASS_MessagePlayer( PLAYER, "bind x \"+ASS_Menu\"")

	end

	ASS_Debug( PLAYER:Nick() .. " has access level " .. PLAYER:GetLevel() .. "\n")
end

function ASS_PlayerDisconnect( PLAYER )

	ASS_LogAction( PLAYER, ASS_ACL_JOIN_QUIT, "disconnected" )

end

function ASS_PlayerSpeech( PLAYER, TEXT, TEAMSPEAK )

	local prefix = ASS_Config["admin_speak_prefix"]
	if (!prefix || prefix == "") then
		prefix = "@"
	end
	local prefixlen = #prefix

	if (PLAYER:IsTempAdmin() && string.sub(TEXT, 1, prefixlen) == prefix) then

		ASS_TellAdmins( PLAYER, ASS_ACL_ADMINSPEECH, string.sub(TEXT, prefixlen+1) )
		ASS_LogAction( PLAYER, ASS_ACL_SPEECH, "said \"" .. TEXT .. "\"" )
		return ""

	end

	if (TEAMSPEAK) then
		ASS_LogAction( PLAYER, ASS_ACL_SPEECH, "said \"" .. TEXT .. "\" to their team" )
	else
		ASS_LogAction( PLAYER, ASS_ACL_SPEECH, "said \"" .. TEXT .. "\"" )
	end

end

function ASS_FindPlayerSteamOrIP( USERID )

	local ID = string.upper(USERID)

	for _, pl in player.Iterator() do

		if (pl:AssId() == ID || pl:SteamID64() == USERID) then
			return pl
		end

	end

	return nil
end

function ASS_FindPlayerUserID( USERID )

	local UID = tonumber(USERID)
	if (UID) then
		for _, pl in player.Iterator() do

			if (pl:UserID() == UID) then

				return pl

			end

		end
	end

	return ASS_FindPlayerSteamOrIP(USERID)
end

function ASS_FindPlayerName( NAME )

	local lNAME = string.lower(NAME)

	for _,pl in player.Iterator() do
		local name = pl:Nick()
		if (string.lower(string.sub(name, 1, #lNAME)) == lNAME) then
			return pl
		end
	end

	return ASS_FindPlayerUserID(NAME)

end

// Takes a player, or their UniqueID, name (or the start of it), UserID or SteamID
function ASS_FindPlayer( UNIQUEID )

	if (isentity(UNIQUEID)) then return IsValid(UNIQUEID) and UNIQUEID or nil end
	if (!UNIQUEID || UNIQUEID == "") then return nil end

	local pl = player.GetByUniqueID(UNIQUEID)

	if (!IsValid(pl)) then
		return ASS_FindPlayerName(UNIQUEID)
	end

	return pl

end

function ASS_MessagePlayer( PLAYER, MESSAGE )
	MESSAGE = string.TrimRight(MESSAGE, "\n")
	PLAYER:PrintMessage(HUD_PRINTCONSOLE, MESSAGE .. "\n")
	PLAYER:ChatPrint(MESSAGE)
end
function ASS_FullNick( PLAYER )			return "\"" .. PLAYER:Nick() .. "\" (" .. PLAYER:SteamID() .. " | " .. PLAYER:IPAddress() .. ")"		end

local NextDateTimeSet = 0

function ASS_Think()

	for _, ply in player.Iterator() do

		if (ply:GetLevel() == ASS_LVL_TEMPADMIN && CurTime() >= ply:GetTAExpiry()) then

			local ranking = PlayerRankings[ ply:AssId() ]
			local rank = ranking and ranking.Rank or ASS_LVL_GUEST

			ASS_LogAction(ply, ASS_ACL_PROMOTE, "Temp admin expired. Back to " .. LevelToString(rank) .. ".")

			ply:SetLevel( rank )
			ASS_RemoveCountdown( ply, "TempAdmin" )

			ASS_SaveRankings();

		end

	end

	if (CurTime() >= NextDateTimeSet) then
		SetGlobalString( "ServerTime", os.date("%H:%M:%S") )
		SetGlobalString( "ServerDate", os.date("%d/%b/%Y") )

		NextDateTimeSet = CurTime() + 1

		// UnbanTime is a date table, like the ones os.date("*t") makes
		for id, ranking in pairs(PlayerRankings) do
			if (ranking.Rank == ASS_LVL_BANNED && ranking.UnbanTime && os.time() >= os.time(ranking.UnbanTime) ) then

				ranking.Rank = ASS_LVL_GUEST
				ranking.UnbanTime = nil
				ASS_SaveRankings();

			end
		end

	end

end

function ASS_SendNoticesRaw( PLAYER )

	for k,v in ipairs(ActiveNotices) do
		ASS_Net.Start("ASS_RawNotice", PLAYER)
			ASS_Net.WriteString( v.Name )
	  		ASS_Net.WriteString( v.Text )
	 		ASS_Net.WriteFloat( v.Duration )
		ASS_Net.Send()
	end

end

function ASS_SendNotice( PLAYER, NAME, TEXT, DURATION )

	ASS_Debug("Sending notice \"" .. TEXT .. "\"\n")

	if (NAME) then
		ASS_Net.Start("ASS_NamedNotice", PLAYER)
		ASS_Net.WriteString( NAME )
	else
		ASS_Net.Start("ASS_Notice", PLAYER)
	end

  		ASS_Net.WriteString( ASS_FormatText(TEXT) )
 		ASS_Net.WriteFloat( DURATION )
	ASS_Net.Send()

end

function ASS_GenerateFixedNoticeName( TEXT, DURATION )

	return "FIXED:" .. util.CRC( tostring(TEXT) .. tostring(DURATION) )

end

function ASS_AddFixedNotice( TEXT, DURATION )

	ASS_AddNamedNotice( ASS_GenerateFixedNoticeName(TEXT, DURATION) , TEXT, DURATION)

	table.insert( ASS_Config["fixed_notices"], { duration = DURATION, text = TEXT } )
	ASS_WriteConfig()

end

function ASS_AddNotice( TEXT, DURATION )

	ASS_AddNamedNotice(nil, TEXT, DURATION)

end

function ASS_AddNamedNotice( NAME, TEXT, DURATION )

	if (!NAME) then

		NAME = "NOTE:" .. util.CRC( tostring(TEXT) .. tostring(DURATION) .. tostring(CurTime()) .. tostring(#ActiveNotices) )

	end

	for k,v in ipairs(ActiveNotices) do

		if (v.Name && v.Name == NAME) then
			table.remove(ActiveNotices, k)
			break
		end

	end

	table.insert( ActiveNotices, { Name = NAME, Text = TEXT, Duration = DURATION } )

	ASS_SendNotice(nil, NAME, TEXT, DURATION)
end

function ASS_FindNoteText( NAME )
	for k,v in ipairs(ActiveNotices) do
		if (v.Name && v.Name == NAME) then
			return v.Text
		end
	end
	return nil
end

function ASS_RemoveNotice( NAME )

	for k,v in ipairs(ActiveNotices) do

		if (v.Name && v.Name == NAME) then
			table.remove(ActiveNotices, k)
			break
		end

	end
	for k,v in ipairs(ASS_Config["fixed_notices"]) do
		if (NAME == ASS_GenerateFixedNoticeName(v.text, v.duration)) then
			table.remove(ASS_Config["fixed_notices"], k)
			ASS_WriteConfig()
			break
		end
	end

	ASS_Net.Start("ASS_RemoveNotice")
 		ASS_Net.WriteString( NAME )
 	ASS_Net.Send()
end


function ASS_Countdown( PLAYER, TEXT, DURATION )
	ASS_Debug("Countdown \"" .. TEXT .. "\" for " .. DURATION .. "\n")
	ASS_Net.Start("ASS_Countdown", PLAYER)
 		ASS_Net.WriteString( TEXT )
 		ASS_Net.WriteFloat( DURATION )
 	ASS_Net.Send()
end

function ASS_CountdownAll( TEXT, DURATION )
	ASS_Countdown( nil, TEXT, DURATION )
end

function ASS_NamedCountdown( PLAYER, NAME, TEXT, DURATION )
	ASS_Debug("Countdown \"" .. TEXT .. "\" for " .. DURATION .. "\n")
	ASS_Net.Start("ASS_NamedCountdown", PLAYER)
		ASS_Net.WriteString( NAME )
		ASS_Net.WriteString( TEXT )
		ASS_Net.WriteFloat( DURATION )
	ASS_Net.Send()
end

function ASS_NamedCountdownAll( NAME, TEXT, DURATION )
	ASS_NamedCountdown( nil, NAME, TEXT, DURATION )
end

function ASS_RemoveCountdown( PLAYER, NAME )
	ASS_Net.Start("ASS_RemoveCountdown", PLAYER)
		ASS_Net.WriteString( NAME )
	ASS_Net.Send()
end

function ASS_RemoveCountdownAll( NAME )
	ASS_RemoveCountdown( nil, NAME )
end

function ASS_BeginProgress( PLAYER, NAME, TEXT, MAXIMUM )
	if (MAXIMUM == 0) then
		return
	end

	ASS_Net.Start("ASS_BeginProgress", PLAYER)
		ASS_Net.WriteString( NAME )
		ASS_Net.WriteString( TEXT )
		ASS_Net.WriteFloat( MAXIMUM )
	ASS_Net.Send()
end

function ASS_IncProgress( PLAYER, NAME, INC )
	ASS_Net.Start("ASS_IncProgress", PLAYER)
		ASS_Net.WriteString( NAME )
		ASS_Net.WriteFloat( INC || 1 )
	ASS_Net.Send()
end

function ASS_EndProgress( PLAYER, NAME )
	ASS_Net.Start("ASS_EndProgress", PLAYER)
		ASS_Net.WriteString( NAME )
	ASS_Net.Send()
end

// Finds the player that PLAYER wants to do something to. If there's no such player, or
// PLAYER isn't allowed to touch them, this tells PLAYER so and returns nil.
function ASS_FindTarget( PLAYER, UNIQUEID, ALLOW_SELF )

	local TARGET = ASS_FindPlayer(UNIQUEID)

	if (!TARGET) then

		ASS_MessagePlayer(PLAYER, "Player not found!")
		return nil

	end

	if (TARGET:IsBetterOrSame(PLAYER) && !(ALLOW_SELF && TARGET == PLAYER)) then

		ASS_MessagePlayer(PLAYER, "Access denied! \"" .. TARGET:Nick() .. "\" has same or better access then you.")
		return nil

	end

	return TARGET

end

// True for ordinary numbers that aren't negative. tonumber() also accepts "nan" and
// "inf", and a time like that would never run out.
local function IsSaneTime( TIME )

	return isnumber(TIME) && TIME >= 0 && TIME < math.huge

end

function ASS_Promote( PLAYER, UNIQUEID, NEWRANK, TIME )

	if (!PLAYER:IsTempAdmin()) then

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return

	end

	if (!table.HasValue(ASS_AssignableLevels, NEWRANK)) then

		ASS_MessagePlayer(PLAYER, "Unknown access level!")
		return

	end

	local TO_CHANGE = ASS_FindTarget(PLAYER, UNIQUEID)
	if (!TO_CHANGE) then return end

	local action = "promote"
	if (NEWRANK > TO_CHANGE:GetLevel()) then
		action = "demote"
	end

	if (NEWRANK <= PLAYER:GetLevel()) then

		ASS_MessagePlayer(PLAYER, "Access denied! Can't " .. action .. " to a higher or equal level then yourself")
		return

	end

	if (NEWRANK == ASS_LVL_TEMPADMIN) then

		local maxTime = tonumber(ASS_Config["max_temp_admin_time"]) or 240

		if (!IsSaneTime(TIME) || TIME == 0 || TIME > maxTime) then

			ASS_MessagePlayer(PLAYER, "Access denied! Temp admin has to be between 1 and " .. maxTime .. " minutes")
			return

		end

	end

	TO_CHANGE:SetLevel( NEWRANK )

	local newRankName = LevelToString(NEWRANK)

	if (NEWRANK == ASS_LVL_TEMPADMIN) then

		TO_CHANGE:SetTAExpiry( CurTime() + (TIME*60) )
		ASS_NamedCountdown( TO_CHANGE, "TempAdmin", "Temp Admin Expires in", TIME * 60 )

		newRankName = LevelToString(NEWRANK, TIME .. " minutes")

	else

		TO_CHANGE:SetTAExpiry( 0 )
		ASS_RemoveCountdown( TO_CHANGE, "TempAdmin" )

	end

	ASS_LogAction( PLAYER, ASS_ACL_PROMOTE, action .. "d " .. ASS_FullNick(TO_CHANGE) .. " to " .. newRankName )
	ASS_MessagePlayer(TO_CHANGE, "You've been " .. action .. "d to " .. newRankName )
	ASS_SaveRankings();

end

// The ban list itself lives in the database, see plugins/ass_pd_bans.lua
function ASS_UnBanPlayer( PLAYER, IS_IP, ID_OR_IP )

	if (!PLAYER:IsTempAdmin()) then

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return

	end

	// These end up in a console command, so make sure that's really all they are
	if (!string.match(ID_OR_IP or "", IS_IP and "^%d+%.%d+%.%d+%.%d+$" or "^STEAM_%d:%d:%d+$")) then

		ASS_MessagePlayer( PLAYER, "That isn't a SteamID or an IP address!")
		return

	end

	if (ASS_RunPluginFunction( "AllowPlayerUnBan", true, PLAYER, IS_IP, ID_OR_IP )) then

		if (IS_IP) then
			asscmd.ConsoleCommand("removeip " .. ID_OR_IP .. "\n")
			asscmd.ConsoleCommand("writeip\n")
		else
			ASS_RemoveBan(ID_OR_IP)

			asscmd.ConsoleCommand("removeid " .. ID_OR_IP .. "\n")
			asscmd.ConsoleCommand("writeid\n")
		end

		if (PlayerRankings[ ID_OR_IP ] && PlayerRankings[ ID_OR_IP ].Rank == ASS_LVL_BANNED) then
			PlayerRankings[ ID_OR_IP ].Rank = ASS_LVL_GUEST
			PlayerRankings[ ID_OR_IP ].UnbanTime = nil
			ASS_SaveRankings();
		end

		if (IS_IP) then
			ASS_LogAction( PLAYER, ASS_ACL_BAN_KICK, "unbanned IP Address \"" .. ID_OR_IP .. "\"" )
		else
			ASS_LogAction( PLAYER, ASS_ACL_BAN_KICK, "unbanned Steam ID \"" .. ID_OR_IP .. "\"" )
		end

		ASS_RunPluginFunction( "PlayerUnbanned", nil, PLAYER, IS_IP, ID_OR_IP )

	end

end


// TIME is in minutes, 0 is permanent
function ASS_BanPlayer( PLAYER, UNIQUEID, TIME, REASON )

	if (!PLAYER:IsTempAdmin()) then

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return

	end

	if (!IsSaneTime(TIME)) then

		ASS_MessagePlayer(PLAYER, "How many minutes should they be banned for? (0 is permanent)")
		return

	end

	local maxTime = tonumber(ASS_Config["max_temp_admin_ban_time"]) or 60

	if (PLAYER:GetLevel() == ASS_LVL_TEMPADMIN && (TIME == 0 || TIME > maxTime)) then

		ASS_MessagePlayer(PLAYER, "Access denied! Temp admins can't ban for longer then " .. maxTime .. " minutes")
		return

	end

	local TO_BAN = ASS_FindTarget(PLAYER, UNIQUEID)
	if (!TO_BAN) then return end

	if (!REASON || REASON == "") then REASON = "Banned" end

	if (ASS_RunPluginFunction( "AllowPlayerBan", true, PLAYER, TO_BAN, TIME, REASON )) then

		local length = TIME == 0 and "permanently" or "for " .. TIME .. " minutes"
		ASS_LogAction( PLAYER, ASS_ACL_BAN_KICK, "banned " .. ASS_FullNick(TO_BAN) .. " " .. length .. " with reason \"" .. REASON .. "\"" )

		ASS_RunPluginFunction( "PlayerBanned", nil, PLAYER, TO_BAN, TIME, REASON )

		TO_BAN:PDBan(PLAYER:Nick(), TIME, REASON)

	end

end

function ASS_KickPlayer( PLAYER, UNIQUEID, REASON )

	if (!PLAYER:IsTempAdmin()) then

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return

	end

	local TO_KICK = ASS_FindTarget(PLAYER, UNIQUEID)
	if (!TO_KICK) then return end

	if (!REASON || REASON == "") then REASON = "Kicked" end

	if (ASS_RunPluginFunction( "AllowPlayerKick", true, PLAYER, TO_KICK, REASON )) then

		ASS_LogAction( PLAYER, ASS_ACL_BAN_KICK, "kicked " .. ASS_FullNick(TO_KICK) .. " with reason \"" .. REASON .. "\"" )

		ASS_RunPluginFunction( "PlayerKicked", nil, PLAYER, TO_KICK, REASON )

		TO_KICK:Kick(REASON)

	end

end

function ASS_Rcon( PLAYER, COMMAND )

	if (!PLAYER:IsOwner()) then

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return

	end

	if (COMMAND == "") then return end

	ASS_LogAction( PLAYER, ASS_ACL_RCON, "executed \"" .. COMMAND .. "\"" )
	asscmd.ConsoleCommand(COMMAND .. "\n")

end

net.Receive( "ASS_Rcon", function(len, pl) ASS_Rcon( pl, net.ReadString() ) end )

// Takes the player to act on off the front of a command's arguments. The console splits
// a SteamID that isn't in quotes at its colons, so this puts it back together.
local function TakeTarget( ARGS )

	local target = table.remove(ARGS, 1)

	if (target && ARGS[1] == ":" && string.match(string.upper(target), "^STEAM_%d$")) then
		for i = 1, math.min(#ARGS, 4) do
			target = target .. table.remove(ARGS, 1)
		end
	end

	return target

end

concommand.Add( "ASS_KickPlayer",
		function (pl, cmd, args)
			local target = TakeTarget(args)
			ASS_KickPlayer( pl, target, table.concat(args, " ") )
		end
	)
concommand.Add( "ASS_BanPlayer",
		function (pl, cmd, args)
			local target = TakeTarget(args)
			local time = tonumber(table.remove(args, 1))
			ASS_BanPlayer( pl, target, time, table.concat(args, " ") )
		end
	)
concommand.Add( "ASS_UnBanPlayer",
		function (pl, cmd, args)
			local target = TakeTarget(args) or ""
			local is_ip = string.sub(target, 1, 5) != "STEAM"

			ASS_UnBanPlayer( pl, is_ip, target )
		end
	)
concommand.Add( "ASS_UnbanList",
		function (pl, cmd, args)

			if (!pl:IsTempAdmin()) then
				ASS_MessagePlayer(pl, "Access Denied!")
				return
			end

			ASS_GetBanList( function(bans)

				if (!pl:IsValid()) then
					for _, ban in ipairs(bans) do
						Msg( ban.ID .. "\t" .. ban.TimeLeft .. "\t" .. ban.Name .. "\n" )
					end
					return
				end

				ASS_BeginProgress(pl, "ASS_BannedPlayer", "Receiving banned list...", #bans)

				// A net message can hold 64KB, 100 bans fit in that easily
				for first = 1, #bans, 100 do
					local last = math.min(first + 99, #bans)

					ASS_Net.Start("ASS_BannedPlayer", pl)
						ASS_Net.WriteShort( last - first + 1 )
						for i = first, last do
							ASS_Net.WriteString( bans[i].Name )
							ASS_Net.WriteString( bans[i].ID )
							ASS_Net.WriteString( bans[i].TimeLeft )
						end
					ASS_Net.Send()
				end

				ASS_Net.Start("ASS_ShowBannedPlayerGUI", pl)
				ASS_Net.Send()

			end )
		end
	)
concommand.Add( "ASS_PromotePlayer",
		function (pl, cmd, args)
			local target = TakeTarget(args)
			local rank = tonumber(args[1])
			local time = tonumber(args[2]) or 60
			ASS_Promote( pl, target, rank, time)
		end
	)
concommand.Add( "ASS_ListPlayers",
		function (pl, cmd, args)

			if (!pl:IsTempAdmin()) then
				ASS_MessagePlayer(pl, "Access Denied!")
				return
			end

			for _, v in player.Iterator() do
				pl:PrintMessage( HUD_PRINTCONSOLE, v:UniqueID() .. "\t" .. v:SteamID() .. "\t" .. LevelToString(v:GetLevel()) .. "\t" .. v:Nick() .. "\n" )
			end
		end
	)
concommand.Add( "ASS_GiveOwnership",
		function (pl, cmd, args)
			if (pl:HasLevel(ASS_LVL_SERVER_OWNER)) then

				local other = ASS_FindPlayer(TakeTarget(args))

				if (!other) then
					ASS_MessagePlayer(pl, "Invalid Player!")
					return
				end

				if (other != pl) then
					other:SetLevel( ASS_LVL_SERVER_OWNER )
					ASS_SaveRankings();

					ASS_MessagePlayer(pl, "Ownership given to " .. other:Nick() .. "!")
				else
					ASS_MessagePlayer(pl, "You're an owner already!")
				end
			else
				ASS_MessagePlayer(pl, "Access Denied!")
			end
		end
	)
concommand.Add("ASS_SetWriterPlugin",
		function(PL,CMD,ARGS)
			if (PL:HasLevel(ASS_LVL_SERVER_OWNER)) then
				local Name = ARGS[1] or "Default Writer"
				local Plugin = ASS_FindPlugin(Name)

				if (!Plugin) then
					ASS_MessagePlayer(PL, "Plugin " .. Name .. " not found!");
					return
				end
				if (!Plugin.AddToLog || !Plugin.LoadRankings || !Plugin.SaveRankings) then
					ASS_MessagePlayer(PL, "Plugin " .. Name .. " isn't a writer plugin!");
					return
				end

				if (ASS_Config["writer"] == Name) then
					ASS_MessagePlayer(PL, "Writer already set to " .. Name);
					return
				end

				ASS_SaveRankings() // just in case everything goes wrong
				ASS_Config["writer"] = Name
				ASS_WriteConfig()
				ASS_SaveRankings()
				ASS_MessagePlayer(PL, "Writer changed to " .. Name);
			else
				ASS_MessagePlayer(PL, "Access Denied!");
			end
		end,
		function(CMD,ARGS)
			local f = ASS_AllPlugins(
					function(plugin) return plugin.AddToLog && plugin.LoadRankings && plugin.SaveRankings end
				)
			local res = {}
			for k,v in ipairs(f) do
				table.insert(res, "ASS_SetWriterPlugin \"" .. v.Name .. "\"")
			end
			return res
		end
	)

hook.Add( "PlayerInitialSpawn", "ASS_PlayerInitialSpawn", ASS_PlayerInitialSpawn)
hook.Add( "PlayerDisconnected", "ASS_PlayerDisconnect", ASS_PlayerDisconnect)
hook.Add( "PlayerSay", "ASS_PlayerSpeech", ASS_PlayerSpeech)
hook.Add( "Initialize", "ASS_Initialize", ASS_Initialize)
hook.Add( "Think", "ASS_Think", ASS_Think)

ASS_Init_Shared()
