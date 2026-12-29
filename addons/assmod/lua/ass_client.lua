include("ass_shared.lua")

// The gamemode asks players for their level as soon as it loads, so don't wait for the server
ASS_Init_Shared()

local PLAYER = FindMetaTable("Player")

// The server and the client don't always agree on somebody's UniqueID, so the server sends its own
local NativeUniqueID = PLAYER.UniqueID
function PLAYER:UniqueID()
	local id = self:GetNWString("ASS_UniqueID", "")
	return id != "" and id or NativeUniqueID(self)
end

function ASS_BanPlayer( INFO )
	if (!IsValid(INFO.Player)) then
		return true
	end
	
	if (#INFO.Reason > 0) then
		RunConsoleCommand("ASS_BanPlayer", INFO.Player:UniqueID(), INFO.Time, INFO.Reason) 
	else
		RunConsoleCommand("ASS_BanPlayer", INFO.Player:UniqueID(), INFO.Time) 
	end
	
	return true
end

function ASS_KickPlayer( INFO )
	if (!IsValid(INFO.Player)) then
		return true
	end

	if (#INFO.Reason > 0) then
		RunConsoleCommand("ASS_KickPlayer", INFO.Player:UniqueID(), INFO.Reason) 
	else
		RunConsoleCommand("ASS_KickPlayer", INFO.Player:UniqueID() ) 
	end
	
	return true
end

function ASS_SetAccess( PLAYER, LEVEL, TIME )

	if (!IsValid(PLAYER)) then
		return true
	end

	if (TIME) then
		RunConsoleCommand("ASS_PromotePlayer", PLAYER:UniqueID(), LEVEL, TIME) 
	else
		RunConsoleCommand("ASS_PromotePlayer", PLAYER:UniqueID(), LEVEL) 
	end
	
end

function ASS_CustomReason(INFO)

	if (!IsValid(INFO.Player)) then return end

	Derma_StringRequest( "Custom Reason...", 
		"Why do you want to " .. INFO.Type .. " " .. INFO.Player:Nick() .. "?", 
		"", 
		function( strTextOut ) 
			table.insert(ASS_Config["reasons"], 	{	name = strTextOut,	reason = strTextOut		} )
			ASS_WriteConfig()
		
			INFO.Reason = strTextOut
			INFO.Function(INFO)
		end 
	)

end

function ASS_KickBanReasonMenu( MENU, INFO )

	for k, v in SortedPairs(ASS_Config["reasons"]) do
		MENU:AddOption( (v.name or ("Unnamed #" .. k)), 
				function() 
					INFO.Reason = v.reason or ""
					INFO.Function(INFO)
				end
			)
	end
	MENU:AddSpacer()
	MENU:AddOption( "Custom...", 
			function() 
				ASS_CustomReason(INFO)
			end
		)

end

function ASS_BanTimeMenu( MENU, PLAYER )

	for k, v in SortedPairs(ASS_Config["ban_times"]) do
		
		local txt = v.name or ("Unnamed #" .. k)
		
		MENU:AddSubMenu( txt, nil, function(NEWMENU) ASS_KickBanReasonMenu( NEWMENU, { ["Type"] = "ban", ["Function"] = ASS_BanPlayer, ["Player"] = PLAYER, ["Time"] = v.time } ) end )
		
	end

end

function ASS_KickReasonMenu( MENUITEM, PLAYER, INFO )

	INFO = {}
	INFO.Function = ASS_KickPlayer
	INFO.Type = "kick"
	INFO.Player = PLAYER
	
	ASS_KickBanReasonMenu(MENUITEM, INFO)

end

function ASS_TempAdminMenu( MENU, PLAYER )

	for k, v in SortedPairs(ASS_Config["temp_admin_times"]) do
		MENU:AddOption(v.name, function() ASS_SetAccess(PLAYER, ASS_LVL_TEMPADMIN, v.time) end )
	end

end

function ASS_AccessMenu( SUBMENU, PLAYER )

	for _, level in ipairs(ASS_AssignableLevels) do

		local item

		if (level == ASS_LVL_TEMPADMIN) then
			item = SUBMENU:AddSubMenu( LevelToString(level), nil, function(NEWMENU) ASS_TempAdminMenu( NEWMENU, PLAYER ) end )
		else
			item = SUBMENU:AddOption( LevelToString(level), function() ASS_SetAccess(PLAYER, level) end )
		end

		item:SetImage( PLAYER:GetLevel() == level and "icon16/tick.png" or LevelIcon[level] )

	end

end

function ASS_DisableOOC( )

		RunConsoleCommand("perp_a_ooct") 	

end

// Called instead of DMenuOption:OnMouseReleased, which always closes the menu after a click
local function MenuItemReleased( self, mousecode )

	self.KeepMenuOpen = false

	DButton.OnMouseReleased( self, mousecode )

	if (IsValid(self) && self.m_MenuClicking && mousecode == MOUSE_LEFT && self:IsEnabled()) then

		self.m_MenuClicking = false

		if (!self.KeepMenuOpen) then
			CloseDermaMenus()
		end

	end

end

// Gives a DMenu, and every sub menu that's added to it, two extras:
//
//	MENU:AddOption( text, clickFunction )
//		If clickFunction returns true the menu stays open, so that you can click it again.
//
//	MENU:AddSubMenu( text, clickFunction, buildFunction )
//		buildFunction( NEWMENU ) fills the sub menu the first time that somebody looks at it.
//		With a buildFunction this returns the menu item, without one it returns the empty
//		sub menu and the item, just like a normal DMenu does.
function ASS_FixMenu( MENU )

	local AddOption = MENU.AddOption
	local AddSubMenu = MENU.AddSubMenu

	function MENU:AddOption( strText, clickFunction )

		local pnl = AddOption( self, strText, function(item)
			if (clickFunction) then item.KeepMenuOpen = clickFunction(item) end
		end )
		pnl.OnMouseReleased = MenuItemReleased

		return pnl

	end

	function MENU:AddSubMenu( strText, clickFunction, buildFunction )

		local SubMenu, pnl = AddSubMenu( self, strText, function(item)
			item.KeepMenuOpen = true
			if (clickFunction) then item.KeepMenuOpen = clickFunction(item) end
		end )
		pnl.OnMouseReleased = MenuItemReleased

		ASS_FixMenu( SubMenu )

		if (!buildFunction) then return SubMenu, pnl end

		local OnCursorEntered = pnl.OnCursorEntered
		local isBuilt = false

		pnl.OnCursorEntered = function(item)
			if (!isBuilt) then
				isBuilt = true
				PCallError( buildFunction, SubMenu )
			end
			OnCursorEntered(item)
		end

		return pnl

	end

end

// Adds an item for every player to SUBMENU, that calls FUNCTION( player, ... ) when it's clicked.
// OPTIONS is a list that can have these in it:
//	"IncludeLocalPlayer"	->	you're in the list as well
//	"HasSubMenu"		->	every player gets a sub menu, that FUNCTION( menu, player, ... ) fills
//	"IncludeAll"		->	adds items for groups of players. Owners get everybody, admins and
//				non-admins, others only get the non-admins
//	"IncludeAllSO"		->	like IncludeAll, but you get all of the groups whether you're an owner or not
// If "HasSubMenu" is used with groups, FUNCTION gets a list of players instead of a player.
function ASS_PlayerMenu( SUBMENU, OPTIONS, FUNCTION, ... )
	
	if (!ispanel(SUBMENU)) then Msg("ASS_PlayerMenu: SUBMENU isn't a menu!\n") return end

	local params = {...}

	local includeSubMenus = table.HasValue(OPTIONS, "HasSubMenu")
	local includeSelf = table.HasValue(OPTIONS, "IncludeLocalPlayer")
	local includeAllSO = table.HasValue(OPTIONS, "IncludeAllSO")
	local includeAll = includeAllSO or table.HasValue(OPTIONS, "IncludeAll")

	local function AddPlayer( PL )

		local pnl

		if (includeSubMenus) then
			pnl = SUBMENU:AddSubMenu( PL:Nick(), nil, function(NEWMENU)
				if (IsValid(PL)) then FUNCTION( NEWMENU, PL, unpack(params) ) end
			end )
		else
			pnl = SUBMENU:AddOption( PL:Nick(), function()
				if (!IsValid(PL)) then return end
				local ok, keepOpen = PCallError( FUNCTION, PL, unpack(params) )
				return keepOpen
			end )
		end

		pnl:SetImage( LevelIcon[PL:GetLevel()] )

	end

	// FILTER decides which players are in the group, and is nil for everybody
	local function AddGroup( MENU, NAME, ICON, FILTER )

		local function GetPlayers()
			local list = {}
			for _, PL in player.Iterator() do
				if ((PL != LocalPlayer() || includeSelf) && (!FILTER || FILTER(PL))) then
					table.insert(list, PL)
				end
			end
			return list
		end

		local pnl

		if (includeSubMenus) then
			pnl = MENU:AddSubMenu( NAME, nil, function(NEWMENU) FUNCTION( NEWMENU, GetPlayers(), unpack(params) ) end )
		else
			pnl = MENU:AddOption( NAME, function()
				local keepOpen = false
				for _, PL in ipairs(GetPlayers()) do
					local ok, res = PCallError( FUNCTION, PL, unpack(params) )
					keepOpen = keepOpen or res
				end
				return keepOpen
			end )
		end

		pnl:SetImage( ICON )

	end

	local function IsStaff( PL ) return PL:IsTempAdmin() end
	local function IsNotStaff( PL ) return !PL:IsTempAdmin() end

	if (includeAll) then

		if (LocalPlayer():IsOwner() || includeAllSO) then
			SUBMENU:AddSubMenu( "All", nil, function(ALLMENU)
				AddGroup( ALLMENU, "Players", "icon16/group.png" )
				AddGroup( ALLMENU, "Non-Admins", "icon16/user.png", IsNotStaff )
				AddGroup( ALLMENU, "Admins", "icon16/user_suit.png", IsStaff )
			end ):SetImage( "icon16/group.png" )
		else
			AddGroup( SUBMENU, "All Non-Admins", "icon16/user.png", IsNotStaff )
		end

		SUBMENU:AddSpacer()

	end

	if (includeSelf) then
		AddPlayer( LocalPlayer() )
	end

	local others = {}
	for _, PL in player.Iterator() do
		if (PL != LocalPlayer()) then table.insert(others, PL) end
	end
	table.sort(others, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)

	if (includeSelf && #others > 0) then
		SUBMENU:AddSpacer()
	end

	for _, PL in ipairs(others) do
		AddPlayer( PL )
	end

	if (!includeSelf && #others == 0) then
		SUBMENU:AddOption( "(none)" )
	end

end

function ASS_Plugins( SUBMENU )

	ASS_RunPluginFunction("AddMenu", nil, SUBMENU )

	if (SUBMENU:ChildCount() == 0) then
		SUBMENU:AddOption("(none)")		
	end
	
end

function ASS_Gamemodes( SUBMENU )

	local function CheckGamemode(PLUGIN)
	
		return	PLUGIN.Gamemodes != nil and
			#PLUGIN.Gamemodes > 0 and
			ASS_PluginCheckGamemode(PLUGIN.Gamemodes)
	
	end

	ASS_RunPluginFunctionFiltered("AddGamemodeMenu", CheckGamemode, nil, SUBMENU )
	
	if (SUBMENU:ChildCount() == 0) then
		SUBMENU:AddOption("(none)")		
	end
	
end

function ASS_Settings( SUBMENU )
	
	if (LocalPlayer():HasLevel(ASS_LVL_SERVER_OWNER)) then
		
		SUBMENU:AddSubMenu("Client Notifications", nil, function(MENU)
			local Items = {}
			Items[1] = MENU:AddOption("Yes", function() RunConsoleCommand("ASS_SetClientTell", "1") end )
			Items[0] = MENU:AddOption("No",	function() RunConsoleCommand("ASS_SetClientTell", "0") end )
		
			local Mode = GetGlobalInt("ASS_ClientTell")
			if (Items[Mode]) then
				Items[Mode]:SetImage("icon16/tick.png")
			end
		end):SetImage("icon16/user_comment.png")
		
		ASS_RunPluginFunction("AddSetting", nil, SUBMENU )
		
		SUBMENU:AddSpacer()
	end
	
	SUBMENU:AddOption( "Clear Config", function() ASS_Config = table.Copy(ASS_DefaultConfig) ASS_WriteConfig() end):SetImage("icon16/page_delete.png")
	SUBMENU:AddOption( "Toggle Notice Bar", function() RunConsoleCommand("ass_togglenoticebar") end):SetImage("icon16/newspaper.png")
end

function ASS_Rcon(TEXT)

	net.Start("ASS_Rcon")
		net.WriteString(TEXT)
	net.SendToServer()

end

function ASS_RconEntry(MENUITEM)

	Derma_StringRequest( "Remote Command...", 
		"What command do you want to execute?", 
		"", 
		function( TEXT ) 

			local found = false
			for k,v in pairs(ASS_Config["rcon"]) do
				if (string.lower(v.cmd) == string.lower(TEXT)) then
					found = true
					break
				end
			end
			
			if (!found) then
				table.insert(ASS_Config["rcon"], { cmd=TEXT } )
				ASS_WriteConfig()
			end
			
			ASS_Rcon(TEXT)

		end 
	)
	
end

function ASS_RconMenu( MENU )

	MENU:AddOption( "Custom...", ASS_RconEntry )
	MENU:AddSpacer()
	for k,v in SortedPairs(ASS_Config["rcon"]) do
		MENU:AddOption( v.cmd, function(MENUITEM) ASS_Rcon(v.cmd) end )
	end

end

local BannedPlayers = {}

function ASS_ShowUnbanList()

	if (#BannedPlayers == 0) then
		Derma_Message( "Nobody is banned.", "Unban a player...", "OK" )
		return
	end
	
	PromptForChoice( "Unban a player...", BannedPlayers, 
		function (DLG, ITEM)
			
			RunConsoleCommand("ASS_UnBanPlayer", ITEM.ID)
			DLG:RemoveItem(DLG.Selection)
		
		end
	)
	
end

function ASS_UnbanMenu( MENUITEM )

	BannedPlayers = {}
	RunConsoleCommand("ASS_UnbanList")

end

function ASS_ShowMenu()

	local MENU = DermaMenu()
	ASS_FixMenu(MENU)
	
	if (!LocalPlayer():IsTempAdmin()) then	

		--MENU:AddSubMenu("Settings", nil, ASS_Settings ):SetImage( "icon16/wrench.png" )
		--MENU:AddSpacer()
		
		ASS_RunPluginFunction("AddNonAdminMenu", nil, MENU )

		if (MENU:ChildCount() == 0) then
			MENU:Remove()
			return	
		end
		
	else
	
		local GamemodeImage = "icon16/sport_soccer.png"
		if (GAMEMODE.ASS_MenuIcon) then
			GamemodeImage = GAMEMODE.ASS_MenuIcon
		end
		
		MENU:AddSubMenu("Set Access", nil, function(NEWMENU) ASS_PlayerMenu(NEWMENU, { "HasSubMenu", "IncludeLocalPlayer" }, ASS_AccessMenu ) end ):SetImage( "icon16/key.png" )
		MENU:AddSubMenu("Kick", nil, function(NEWMENU) ASS_PlayerMenu(NEWMENU, { "HasSubMenu", "IncludeLocalPlayer" }, ASS_KickReasonMenu ) end ):SetImage( "icon16/error.png" )
		MENU:AddSubMenu("Ban", nil, function(NEWMENU) ASS_PlayerMenu(NEWMENU, { "HasSubMenu", "IncludeLocalPlayer" }, ASS_BanTimeMenu ) end ):SetImage( "icon16/delete.png" )
		MENU:AddOption("Unban...", ASS_UnbanMenu ):SetImage( "icon16/add.png" )
		MENU:AddSpacer()
		MENU:AddSubMenu("Rcon", nil, ASS_RconMenu ):SetImage( "icon16/application_osx_terminal.png" )
		MENU:AddSpacer()
		--MENU:AddSubMenu("Settings", nil, ASS_Settings ):SetImage( "icon16/wrench.png" )
		--MENU:AddSpacer()
		MENU:AddSubMenu("Plugins", nil, ASS_Plugins ):SetImage( "icon16/bricks.png" )
		MENU:AddSubMenu( GAMEMODE.Name, nil, ASS_Gamemodes ):SetImage(GamemodeImage)
		MENU:AddOption("Disable OOC", ASS_DisableOOC):SetImage("icon16/error.png")

		ASS_RunPluginFunction("AddMainMenu", nil, MENU )

	end
	
	MENU:Open( 100, 100 )
	ASS_MenuShowing = true
	timer.Simple( 0, function() input.SetCursorPos(110, 110) end )
	
	ASS_Debug( "menu opened\n")

end

function ASS_HideMenu()

	CloseDermaMenus()
	ASS_Debug( "menu hiding\n")
	ASS_MenuShowing = false

end

local CountDownPanel = nil
local NoticePanel = nil

local function GetCountDownPanel()

	if (!IsValid(CountDownPanel)) then 	
		CountDownPanel = vgui.Create("DCountDownList")
		if (IsValid(NoticePanel)) then
			NoticePanel.CountDownPanel = CountDownPanel
		end
	end

	return CountDownPanel

end

// The notice bar takes up the width that's left over by the countdowns
local function UpdateNoticePanel()

	if (IsValid(NoticePanel)) then	
		NoticePanel:InvalidateLayout()
	end

end

function ASS_Countdown( NAME, TEXT, DURATION ) 
	
	GetCountDownPanel():AddCountdown(NAME, TEXT, DURATION)
	UpdateNoticePanel()

end

function ASS_RemoveCountdown( NAME ) 
	
	if (!IsValid(CountDownPanel)) then return end
	
	CountDownPanel:RemoveCountdown( NAME )
	UpdateNoticePanel()

end

function ASS_BeginProgress( NAME, TEXT, MAXIMUM ) 
	
	if (MAXIMUM == 0) then return end

	GetCountDownPanel():AddProgress(NAME, TEXT, MAXIMUM)
	UpdateNoticePanel()

end

function ASS_IncProgress( NAME, INC ) 
	
	if (!IsValid(CountDownPanel)) then return end
	
	CountDownPanel:IncProgress(NAME, INC || 1)

end

function ASS_EndProgress( NAME ) 

	ASS_RemoveCountdown( NAME )

end

function ASS_ShouldShowNoticeBar()

	if (GAMEMODE.ASS_HideNoticeBar) then
		return false
	end

	return (tonumber(ASS_Config["show_notice_bar"]) or 1) == 1

end

function ASS_Notice( NAME, TEXT, DURATION ) 
	
	/*
	if (!IsValid(NoticePanel)) then 	
		NoticePanel = vgui.Create("DNoticePanel")	
		NoticePanel.CountDownPanel = CountDownPanel
		NoticePanel:SetVisible( ASS_ShouldShowNoticeBar() )
	end
	
	NoticePanel:AddNotice(NAME, TEXT, DURATION)
	*/
end

function ASS_RemoveNotice( NAME ) 
	
	if (!IsValid(NoticePanel)) then return end
	
	NoticePanel:RemoveNotice(NAME)
end

function ASS_ToggleNoticeBar( PLAYER, CMD, ARGS )

	if (ASS_Config["show_notice_bar"] == 0) then
		ASS_Config["show_notice_bar"] = 1
	else
		ASS_Config["show_notice_bar"] = 0
	end
	ASS_WriteConfig()
	
	if (IsValid(NoticePanel)) then
		NoticePanel:SetVisible( ASS_ShouldShowNoticeBar() )
	end

end
concommand.Add("ASS_ToggleNoticeBar", ASS_ToggleNoticeBar)

concommand.Add("+ASS_Menu", ASS_ShowMenu)
concommand.Add("-ASS_Menu", ASS_HideMenu)

function ASS_Initialize()

	// Garry's Mod loads everything in lua/vgui by itself, this is in case it didn't
	for _, name in ipairs({ "DCountDownList", "DCountDownPanel", "DNoticePanel", "DProgressPanel", "DSingleChoiceDialog", "DTextEntryDialog" }) do
		if (!vgui.GetControlTable(name)) then
			include("vgui/" .. string.lower(name) .. ".lua")
		end
	end

	ASS_LoadPlugins()
	
end
hook.Add("Initialize", "ASS_Initialize", ASS_Initialize)

ASS_Net.Receive( "ASS_BannedPlayer", 
			function(UM)
				local count = UM:ReadShort()

				for i = 1, count do
					local name = UM:ReadString()
					local id = UM:ReadString()
					local timeLeft = UM:ReadString()

					table.insert( BannedPlayers, { Text = name .. " (" .. id .. ") - " .. timeLeft, ID = id } )
				end

				ASS_IncProgress("ASS_BannedPlayer", count)
			end
		)
ASS_Net.Receive( "ASS_ShowBannedPlayerGUI", 
			function(UM)
				ASS_EndProgress("ASS_BannedPlayer")
				ASS_ShowUnbanList()
			end
		)
ASS_Net.Receive( "ASS_NamedCountdown", 
			function(UM)
				ASS_Countdown( UM:ReadString(), UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_Countdown", 
			function(UM)
				ASS_Countdown( nil, UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_RemoveCountdown", 
			function(UM)
				ASS_RemoveCountdown( UM:ReadString() )
			end
		)	
ASS_Net.Receive( "ASS_NamedNotice", 
			function(UM)
				ASS_Notice( UM:ReadString(), UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_Notice", 
			function(UM)
				ASS_Notice( nil, UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_RemoveNotice", 
			function(UM)
				ASS_RemoveNotice( UM:ReadString() )
			end
		)	
ASS_Net.Receive( "ASS_BeginProgress", 
			function(UM)
				ASS_BeginProgress( UM:ReadString(), UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_IncProgress", 
			function(UM)
				ASS_IncProgress( UM:ReadString(), UM:ReadFloat() )
			end
		)
ASS_Net.Receive( "ASS_EndProgress", 
			function(UM)
				ASS_EndProgress( UM:ReadString() )
			end
		)
