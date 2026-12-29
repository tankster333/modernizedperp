local PLUGIN = {}

PLUGIN.Name = "Map"
PLUGIN.Author = "RedMist"
PLUGIN.Date = "15th March 2011"
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = true
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2
PLUGIN.Gamemodes = {}

if (SERVER) then

	ASS_NewLogLevel("ASS_ACL_MAP")

	local MAPS_PER_MESSAGE = 200

	// The menu asks for this the first time that an admin opens it
	function PLUGIN.RefreshMapList(PLAYER)

		if (!IsValid(PLAYER) || !PLAYER:IsTempAdmin()) then return end

		local allMaps = file.Find("maps/*.bsp", "GAME")
		for k,v in ipairs(allMaps) do
			allMaps[k] = string.StripExtension(string.lower( v ))
		end
		table.sort(allMaps)

		ASS_Net.Start( "ASS_MapListInit", PLAYER )
			ASS_Net.WriteShort( #allMaps )
			ASS_Net.WriteString( game.GetMap() )
		ASS_Net.Send()

		for first = 1, #allMaps, MAPS_PER_MESSAGE do
			local last = math.min(first + MAPS_PER_MESSAGE - 1, #allMaps)

			ASS_Net.Start( "ASS_MapListItem", PLAYER )
				ASS_Net.WriteShort( last - first + 1 )
				for i = first, last do
					ASS_Net.WriteString( allMaps[i] )
				end
			ASS_Net.Send()
		end

		ASS_Net.Start( "ASS_MapListDone", PLAYER )
		ASS_Net.Send()

	end
	concommand.Add("ASS_RefreshMapList", PLUGIN.RefreshMapList)

	function PLUGIN.DoChangeMap( PLAYER, MAP )

		// If they've left since they scheduled the change, log it as the console. Asking a
		// player who's gone for their name is an error, and then the map wouldn't change.
		if (!IsValid(PLAYER)) then PLAYER = NULL end

		ASS_LogAction( PLAYER, ASS_ACL_MAP, "changed map to " .. MAP )

		RunConsoleCommand( "changelevel", MAP )

	end

	function PLUGIN.ChangeMap( PLAYER, CMD, ARGS )

		if (!PLAYER:IsOwner()) then
			ASS_MessagePlayer( PLAYER, "Access Denied!" )
			return
		end

		local MAP = ARGS[1] or ""
		local TIME = tonumber(ARGS[2]) or 0

		if (MAP == "" || !file.Exists("maps/" .. MAP .. ".bsp", "GAME")) then
			ASS_MessagePlayer( PLAYER, "This server doesn't have the map \"" .. MAP .. "\"" )
			return
		end

		if (ASS_RunPluginFunction( "AllowMapChange", true, MAP, TIME )) then

			if (TIME > 0) then

				ASS_LogAction( PLAYER, ASS_ACL_MAP, "scheduled a map change to " .. MAP .. " in " .. TIME .. " seconds" )

				ASS_NamedCountdownAll( "MapChange", "Map change to " .. MAP, TIME )

				timer.Create( "ASS_MapChange", TIME, 1, function() PLUGIN.DoChangeMap( PLAYER, MAP ) end )

			else

				PLUGIN.DoChangeMap( PLAYER, MAP )

			end
		end

	end
	concommand.Add("ASS_ChangeMap", PLUGIN.ChangeMap)

	function PLUGIN.RestartMap(PLAYER, CMD, ARGS)

		PLUGIN.ChangeMap( PLAYER, CMD, { game.GetMap(), ARGS[1] } )

	end
	concommand.Add("ASS_RestartMap", PLUGIN.RestartMap)


	function PLUGIN.AbortChangeMap( PLAYER, CMD, ARGS )

		if (!PLAYER:IsOwner()) then
			ASS_MessagePlayer( PLAYER, "Access Denied!" )
			return
		end

		if (!timer.Exists( "ASS_MapChange" )) then
			ASS_MessagePlayer( PLAYER, "There's no map change to abort" )
			return
		end

		timer.Remove( "ASS_MapChange" )
		ASS_RemoveCountdownAll( "MapChange" )
		ASS_LogAction( PLAYER, ASS_ACL_MAP, "aborted the map change" )

	end
	concommand.Add("ASS_AbortChangeMap", PLUGIN.AbortChangeMap)
end

if (CLIENT) then

	local allMaps = {}
	local maplistLoaded = false
	local numToLoad = 0
	local currentMap = ""

	function PLUGIN.AddToFavourites(MAP)
		if (!MAP) then return end

		local LMAP = string.lower(MAP)
		ASS_Config["maps"] = ASS_Config["maps"] || {}
		table.RemoveByValue(ASS_Config["maps"], LMAP)

		table.insert(ASS_Config["maps"], LMAP)
		if (#ASS_Config["maps"] > 10) then
			table.remove(ASS_Config["maps"], 1)
		end

		ASS_WriteConfig()
	end

	// MAP is the name of a map, nil for the map we're on, or true to ask for a name
	function PLUGIN.ChangeMap(MAP, TIME)

		if (MAP == nil) then

			RunConsoleCommand("ASS_RestartMap", TIME )
			PLUGIN.AddToFavourites(currentMap)

		elseif (isstring(MAP)) then

			RunConsoleCommand("ASS_ChangeMap", MAP, TIME)
			PLUGIN.AddToFavourites(MAP)

		else

			Derma_StringRequest( "Map...",
				"Which map do you want to switch to?",
				currentMap,
				function( strTextOut )
					RunConsoleCommand("ASS_ChangeMap", strTextOut, TIME)
					PLUGIN.AddToFavourites(strTextOut)
				end
			)

		end

	end

	function PLUGIN.TimeMenu(MENU, MAP)

		MENU:AddOption( "Now", 		function() PLUGIN.ChangeMap(MAP, 0) end 	)
		MENU:AddSpacer()
		MENU:AddOption( "30 seconds",	function() PLUGIN.ChangeMap(MAP, 30) end 	)
		MENU:AddOption( "1 minute",	function() PLUGIN.ChangeMap(MAP, 60) end	)
		MENU:AddOption( "3 minutes",	function() PLUGIN.ChangeMap(MAP, 3 * 60) end	)
		MENU:AddOption( "5 minutes",	function() PLUGIN.ChangeMap(MAP, 5 * 60) end	)
		MENU:AddOption( "15 minutes",	function() PLUGIN.ChangeMap(MAP, 15 * 60) end	)
		MENU:AddOption( "30 minutes",	function() PLUGIN.ChangeMap(MAP, 30 * 60) end	)
		MENU:AddOption( "1 hour",	function() PLUGIN.ChangeMap(MAP, 60 * 60) end	)

	end

	local MAPS_PER_MENU = 30

	function PLUGIN.BlockMenu(MENU, BLOCK)

		for k,v in ipairs(BLOCK) do

			MENU:AddSubMenu( v, nil, function(NEWMENU) PLUGIN.TimeMenu(NEWMENU, v ) end )

		end

	end

	function PLUGIN.FavouritesMenu(MENU)

		if (ASS_Config["maps"] == nil || #ASS_Config["maps"] == 0) then

			MENU:AddOption( "(none)" )

		else

			PLUGIN.BlockMenu(MENU,ASS_Config["maps"])

		end

	end

	function PLUGIN.MapMenu(MENU)

		if (!maplistLoaded) then

			local percent = numToLoad > 0 and math.floor((#allMaps / numToLoad) * 100) or 0
			MENU:AddOption("Not loaded (" .. percent .. "%)" )
			return

		end

		MENU:AddSubMenu( "Current (".. currentMap..")", nil, function(NEWMENU) PLUGIN.TimeMenu( NEWMENU, nil ) end )
		MENU:AddSubMenu( "Custom" , nil, function(NEWMENU) PLUGIN.TimeMenu(NEWMENU, true ) end )
		MENU:AddSubMenu( "Favourites" , nil, function(NEWMENU) PLUGIN.FavouritesMenu(NEWMENU) end )
		MENU:AddSpacer()

		if (#allMaps <= MAPS_PER_MENU) then

			PLUGIN.BlockMenu(MENU, allMaps)
			return

		end

		for first = 1, #allMaps, MAPS_PER_MENU do

			local last = math.min(first + MAPS_PER_MENU - 1, #allMaps)
			local block = {}
			for i = first, last do
				table.insert(block, allMaps[i])
			end

			MENU:AddSubMenu( first .. " .. " .. last, nil, function(NEWMENU) PLUGIN.BlockMenu( NEWMENU, block ) end )

		end

	end

	function PLUGIN.AbortMapChange(MENUITEM)

		RunConsoleCommand("ASS_AbortChangeMap")
		return true

	end

	function PLUGIN.AddMainMenu(DMENU)

		if (!maplistLoaded) then
			RunConsoleCommand("ASS_RefreshMapList")
		end

		DMENU:AddSpacer()
		DMENU:AddSubMenu( "Change Map", nil, PLUGIN.MapMenu ):SetImage( "icon16/map.png" )
		DMENU:AddOption( "Abort Change Map", PLUGIN.AbortMapChange ):SetImage( "icon16/map_delete.png" )

	end

	ASS_Net.Receive( "ASS_MapListInit", function (UMSG)

			numToLoad = UMSG:ReadShort()
			currentMap = UMSG:ReadString()
			maplistLoaded = false
			allMaps = {}

		end )

	ASS_Net.Receive( "ASS_MapListItem", function (UMSG)

			for i = 1, UMSG:ReadShort() do
				table.insert(allMaps, UMSG:ReadString())
			end

		end )

	ASS_Net.Receive( "ASS_MapListDone", function (UMSG)

			maplistLoaded = true

		end )
end

ASS_RegisterPlugin(PLUGIN)
