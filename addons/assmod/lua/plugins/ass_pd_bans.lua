local PLUGIN = {}

PLUGIN.Name = "Bans"
PLUGIN.Author = "RedMist"
PLUGIN.Date = ""
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = false
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2
PLUGIN.Gamemodes = {}

if (!SERVER) then return end

// Bans are kept in the `server_bans` table, where the website and other servers can see
// them too. This is a copy of it, so that ass_security.lua can check people as they join.
// [SteamID] = the os.time() that the ban runs out, or 0 if it's permanent
local Bans = {}

// How many bans of a day or longer somebody can get before they're banned for good
local MAX_STRIKES = 5

local TimeUnits = {
	{ 40320,	"Month"		},
	{ 10080,	"Week"		},
	{ 1440,		"Day"		},
	{ 60,		"Hour"		},
	{ 1,		"Minute"	},
}

local function FixedTime ( minutes )
	if (minutes <= 0) then return "Permanent" end

	for _, unit in ipairs(TimeUnits) do
		if (minutes >= unit[1] || unit[1] == 1) then
			local amount = math.max(math.Round(minutes / unit[1]), 1)
			return amount .. " " .. unit[2] .. (amount == 1 and "" or "s")
		end
	end
end

// The gamemode picks a database in GM:Initialize, which is after the plugins are loaded.
// Asking for something before that would make it connect with the default settings.
local function DatabaseReady ( )
	return PERP && PERP.DB && PERP.DB.GetBackend() != "uninitialized"
end

// Returns when the ban on this SteamID runs out (0 is never), or nil if there isn't one
function ASS_GetBan ( steamID )
	local unbanTime = Bans[steamID]

	if (!unbanTime) then return nil end
	if (unbanTime != 0 && unbanTime <= os.time()) then return nil end

	return unbanTime
end

function ASS_RefreshBans ( )
	if (!DatabaseReady()) then return end

	// `unban_time` is text, so this only compares times that are as long as the current one (10
	// digits). That skips the 0 of a permanent ban, and bans that last for centuries.
	PERP.DB.Query("DELETE FROM `server_bans` WHERE LENGTH(`unban_time`)=10 AND `unban_time`<'" .. os.time() .. "'")

	PERP.DB.Query("SELECT `steamid`, `unban_time` FROM `server_bans`", function ( res, ok )
		// Keep the bans we know about if the database is having problems
		if (!ok) then return end

		Bans = {}

		for _, ban in ipairs(res) do
			Bans[ban[1]] = tonumber(ban[2])
		end
	end)
end
timer.Create("ASS_RefreshBans", 30, 0, ASS_RefreshBans)
hook.Add("PERP_DatabaseConnected", "ASS_RefreshBans", function ( ) ASS_RefreshBans() end)

// Calls callback with a list of { ID = , Name = , TimeLeft = }
function ASS_GetBanList ( callback )
	PERP.DB.Query("SELECT `steamid`, `banned_name`, `unban_time` FROM `server_bans`", function ( res )
		local list = {}

		for _, ban in ipairs(res) do
			local unbanTime = tonumber(ban[3]) or 0
			local minutesLeft = unbanTime == 0 and 0 or math.max((unbanTime - os.time()) / 60, 1)

			table.insert(list, { ID = ban[1], Name = ban[2], TimeLeft = FixedTime(minutesLeft) })
		end

		table.sort(list, function ( a, b ) return string.lower(a.Name) < string.lower(b.Name) end)

		callback(list)
	end)
end

function ASS_RemoveBan ( steamID )
	Bans[steamID] = nil

	PERP.DB.Prepare("DELETE FROM `server_bans` WHERE `steamid`=?", { steamID }, function ( ) ASS_RefreshBans() end)
end

// `unban_time_fixed` is the time that's left in words, for the website
local function UpdateBanTimes ( )
	if (!DatabaseReady()) then return end

	PERP.DB.Query("SELECT `steamid`, `unban_time`, `unban_time_fixed` FROM `server_bans`", function ( res )
		for _, ban in ipairs(res) do
			local unbanTime = tonumber(ban[2]) or 0
			local text = FixedTime(unbanTime == 0 and 0 or math.max((unbanTime - os.time()) / 60, 1))

			if (text != ban[3]) then
				PERP.DB.Prepare("UPDATE `server_bans` SET `unban_time_fixed`=? WHERE `steamid`=?", { text, ban[1] })
			end
		end
	end)
end
timer.Create("ASS_UpdateBanTimes", 60, 0, UpdateBanTimes)

local PLAYER = FindMetaTable("Player")

// Bans a player for banTime minutes, 0 is permanent.
// Nothing here may count on the player still being around once the database has answered.
function PLAYER:PDBan ( bannerName, banTime, banReason )
	banTime = tonumber(banTime)

	if (!banTime || !(banTime >= 0 && banTime < math.huge)) then
		ErrorNoHaltWithStack("PDBan needs the length of the ban in minutes")
		return
	end

	banTime = math.ceil(banTime)
	bannerName = tostring(bannerName or "Console")
	banReason = tostring(banReason or "Banned")

	if (self:IsBot()) then self:Kick(banReason) return end

	local steamID = self:SteamID()
	local bannedName = self:Nick()

	local function saveBan ( minutes, reason )
		local unbanTime = minutes == 0 and 0 or os.time() + minutes * 60

		Bans[steamID] = unbanTime

		PERP.DB.Prepare("REPLACE INTO `server_bans` (`steamid`, `unban_time`, `unban_time_fixed`, `banner_name`, `reason`, `banned_name`) VALUES (?, ?, ?, ?, ?, ?)",
			{ steamID, tostring(unbanTime), FixedTime(minutes), bannerName, reason, bannedName },
			function ( ) ASS_RefreshBans() end)

		if (IsValid(self)) then self:Kick(reason) end
	end

	PERP.DB.Prepare("INSERT INTO `server_bans_logs` (`steamid`, `type`, `committed_by`, `reason`) VALUES (?, 'server ban', ?, ?)", { steamID, bannerName, banReason })

	if (banTime != 0 && banTime < 1440) then
		saveBan(banTime, banReason)
		return
	end

	// A day or longer is a strike, and that has to be counted before we know how long the
	// ban will be. Don't let them back in, or stay, while the database is working on it.
	Bans[steamID] = banTime == 0 and 0 or os.time() + banTime * 60
	timer.Simple(5, function ( ) if (IsValid(self)) then self:Kick(banReason) end end)

	PERP.DB.Prepare("UPDATE `ip_intel` SET `strikes`=`strikes`+1 WHERE `steamid`=?", { steamID })
	PERP.DB.Prepare("INSERT INTO `server_bans_points` (`steamid`, `time`) VALUES (?, ?)", { steamID, tostring(os.time() + (1440 * 60 * 31)) })

	PERP.DB.Prepare("SELECT `strikes` FROM `ip_intel` WHERE `steamid`=?", { steamID }, function ( res )
		local strikes = res[1] && tonumber(res[1][1]) or 0

		if (strikes >= MAX_STRIKES) then
			saveBan(0, "Struck Out ( " .. banReason .. " )")
		else
			saveBan(banTime, banReason)
		end
	end)
end

ASS_RegisterPlugin(PLUGIN)
