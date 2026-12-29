
// Runs a function without letting an error in it break the caller.
// Returns true and the function's first return value, or just false if it errored.
function PCallError( FUNC, ... )

	local ok, ret = pcall( FUNC, ... )

	if (!ok) then
		ErrorNoHaltWithStack( tostring(ret) )
		return false
	end

	return true, ret

end

ASS_LVL_SERVER_OWNER	= 0
ASS_LVL_SUPER_ADMIN		= 1
ASS_LVL_ADMIN			= 2
ASS_LVL_MOD				= 3
ASS_LVL_TEMPADMIN		= 10
ASS_LVL_PREMIUM			= 96
ASS_LVL_DIAMOND			= 97
ASS_LVL_GOLD			= 98
ASS_LVL_SILVER			= 99
ASS_LVL_BRONZE			= 100
ASS_LVL_GUEST			= 200
ASS_LVL_BANNED			= 255

// The ranks that can be handed out from the "Set Access" menu, highest first.
// Owner is missing on purpose, that's what ASS_GiveOwnership is for.
ASS_AssignableLevels = {
	ASS_LVL_SUPER_ADMIN,
	ASS_LVL_ADMIN,
	ASS_LVL_MOD,
	ASS_LVL_TEMPADMIN,
	ASS_LVL_PREMIUM,
	ASS_LVL_DIAMOND,
	ASS_LVL_GOLD,
	ASS_LVL_SILVER,
	ASS_LVL_BRONZE,
	ASS_LVL_GUEST,
}

ASS_VERSION = "Underscore Gaming"

LevelIcon		= {}
LevelIcon[ASS_LVL_SERVER_OWNER]	= "icon16/user_suit.png"
LevelIcon[ASS_LVL_SUPER_ADMIN] 	= "icon16/user_gray.png"
LevelIcon[ASS_LVL_ADMIN]		= "icon16/shield.png"
LevelIcon[ASS_LVL_MOD]			= "icon16/asterisk_yellow.png"
LevelIcon[ASS_LVL_TEMPADMIN]	= "icon16/time.png"
LevelIcon[ASS_LVL_PREMIUM]		= "icon16/award_star_gold_3.png"
LevelIcon[ASS_LVL_DIAMOND]		= "icon16/ruby.png"
LevelIcon[ASS_LVL_GOLD]			= "icon16/medal_gold_1.png"
LevelIcon[ASS_LVL_SILVER]		= "icon16/medal_silver_1.png"
LevelIcon[ASS_LVL_BRONZE]		= "icon16/medal_bronze_1.png"
LevelIcon[ASS_LVL_GUEST]		= "icon16/user.png"
LevelIcon[ASS_LVL_BANNED]		= "icon16/user_delete.png"

function ASS_Init_Shared()

	local PLAYER = FindMetaTable("Player")

	function PLAYER:GetLevel()		return self:GetNWInt("ASS_isAdmin", ASS_LVL_GUEST)	end
	function PLAYER:HasLevel(n)		return self:GetLevel() <= n							end

	function PLAYER:IsOwner()		return self:HasLevel(ASS_LVL_SERVER_OWNER)	end
	function PLAYER:IsSuperAdmin()	return self:HasLevel(ASS_LVL_SUPER_ADMIN)	end
	function PLAYER:IsAdmin()		return self:HasLevel(ASS_LVL_ADMIN)			end
	function PLAYER:IsTempAdmin()	return self:HasLevel(ASS_LVL_TEMPADMIN)		end
	function PLAYER:IsPremium()		return self:HasLevel(ASS_LVL_PREMIUM)		end
	function PLAYER:IsDiamond()		return self:HasLevel(ASS_LVL_DIAMOND)		end
	function PLAYER:IsGold()		return self:HasLevel(ASS_LVL_GOLD)			end
	function PLAYER:IsSilver()		return self:HasLevel(ASS_LVL_SILVER)		end
	function PLAYER:IsBronze()		return self:HasLevel(ASS_LVL_BRONZE)		end

	function PLAYER:IsGuest()		return self:GetLevel() >= ASS_LVL_GUEST && self:GetLevel() < ASS_LVL_BANNED	end
	function PLAYER:IsUnwanted()	return self:GetLevel() >= ASS_LVL_BANNED	end

	function PLAYER:IsBetterOrSame(PL2)
		// A NULL player is the server console, which outranks everybody
		if (!IsValid(PL2)) then return false end
		return self:GetLevel() <= PL2:GetLevel()
	end

	function PLAYER:GetTAExpiry()	return self:GetNWFloat("ASS_tempAdminExpiry", 0)	end
	function PLAYER:AssId()			return self:SteamID()	end

end

function IncludeSharedFile( S )

	if (SERVER) then
		AddCSLuaFile(S)
	end

	include(S)

end

function LevelToString( LEVEL, TIME )

	if (LEVEL <= ASS_LVL_SERVER_OWNER) then								return "Owner";
	elseif (LEVEL <= ASS_LVL_SUPER_ADMIN) then							return "Super Admin";
	elseif (LEVEL <= ASS_LVL_ADMIN) then								return "Admin";
	elseif (LEVEL <= ASS_LVL_MOD) then									return "Mod";
	elseif (LEVEL <= ASS_LVL_TEMPADMIN) then							if (TIME) then return "Admin for " .. TIME else return "Temp Admin" end
	elseif (LEVEL <= ASS_LVL_PREMIUM) then								return "Premium VIP";
	elseif (LEVEL <= ASS_LVL_DIAMOND) then								return "Diamond VIP";
	elseif (LEVEL <= ASS_LVL_GOLD) then									return "Gold VIP";
	elseif (LEVEL <= ASS_LVL_SILVER) then								return "Silver VIP";
	elseif (LEVEL <= ASS_LVL_BRONZE) then								return "Bronze VIP";
	elseif (LEVEL < ASS_LVL_BANNED) then								return "Guest"
	else
		//mofo must be banned
		return "Banned";
	end
end

local function ConVarText( NAME )

	local cvar = GetConVar(NAME)
	return cvar and cvar:GetString() or ""

end

function ASS_FormatText( TEXT )

	if (CLIENT) then
		TEXT = string.Replace(TEXT, "%assmod%", ASS_VERSION )

		TEXT = string.Replace(TEXT, "%cl_time%", os.date("%H:%M:%S") )
		TEXT = string.Replace(TEXT, "%cl_date%",  os.date("%d/%b/%Y") )
		TEXT = string.Replace(TEXT, "%cl_timedate%", os.date("%H:%M:%S") .. " " ..  os.date("%d/%b/%Y") )

		TEXT = string.Replace(TEXT, "%sv_time%", GetGlobalString("ServerTime") )
		TEXT = string.Replace(TEXT, "%sv_date%", GetGlobalString("ServerDate") )
		TEXT = string.Replace(TEXT, "%sv_timedate%", GetGlobalString("ServerTime") .. " " .. GetGlobalString("ServerDate") )

		TEXT = string.Replace(TEXT, "%hostname%", GetHostName() )
		TEXT = string.gsub(TEXT, "%%%&([%w_]+)%%", ConVarText)
	end
	if (SERVER) then

		TEXT = string.Replace(TEXT, "%map%", game.GetMap() )
		TEXT = string.Replace(TEXT, "%gamemode%", gmod.GetGamemode().Name )

		TEXT = string.gsub(TEXT, "%%@([%w_]+)%%", ConVarText)

	end

	TEXT = ASS_RunPluginFunction("FormatText", TEXT, TEXT)


	return TEXT

end

IncludeSharedFile("ass_plugins.lua")
IncludeSharedFile("ass_debug.lua")
IncludeSharedFile("ass_config.lua")
