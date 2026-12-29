

local Plugins = {}

// Logging levels are just globals that hold their own name
function ASS_NewLogLevel( ID )

	_G[ID] = ID

end

function ASS_FindPlugin(NAME)
	for _,plugin in ipairs(Plugins) do
		if (plugin.Name == NAME) then
			return plugin
		end
	end
	return nil
end

function ASS_AllPlugins(f)
	local t = {}
	for _, plugin in ipairs(Plugins) do
		if (!f || f(plugin)) then
			table.insert(t, plugin)
		end
	end
	return t
end

// Calls NAME on every plugin that has it, and stops at the first one that returns something.
// A plugin that errors is reported and skipped.
function ASS_RunPluginFunctionFiltered( NAME, FILTER_FUNC, DEF_RETURN, ... )

	for _,plugin in ipairs(Plugins) do

		if (plugin[NAME] && (!FILTER_FUNC || FILTER_FUNC(plugin))) then

			local ok, ret = PCallError( plugin[NAME], ... )

			if (ok && ret != nil) then

				return ret

			end

		end

	end

	return DEF_RETURN

end

function ASS_RunPluginFunction( NAME, DEF_RETURN, ... )

	local filter = nil

	if (NAME == "AddMenu") then
		filter = function(plugin) return plugin.Enabled != false end
	end

	return ASS_RunPluginFunctionFiltered( NAME, filter, DEF_RETURN, ... )

end

function ASS_PluginCheckGamemode( LIST )

	if (LIST == nil || #LIST == 0) then
		return true
	end

	for k,v in pairs(LIST) do
		local lv = string.lower(v)
		local gm = gmod.GetGamemode()

		while (gm) do
			if (string.lower(gm.Name or "") == lv) then
				return true
			end

			gm = gm.BaseClass
		end
	end

	return false

end

ASS_API_VERSION = 2

function ASS_RegisterPlugin( PLUGIN )

	if (!PLUGIN.APIVersion || PLUGIN.APIVersion != ASS_API_VERSION) then

		Msg( "ASS Plugin -> " .. PLUGIN.Filename .. " not registered (incorrect API version)\n" )
		ASS_Debug( "ASS Plugin -> " .. PLUGIN.Filename .. " not registered (incorrect API version)\n" )
		return

	end

	if (!ASS_PluginCheckGamemode(PLUGIN.Gamemodes)) then

		ASS_Debug( "ASS Plugin -> " .. PLUGIN.Filename .. " not registered (gamemode check failed)\n" )
		return

	end

	if (SERVER && PLUGIN.ClientSide) then

		AddCSLuaFile(PLUGIN.Filename)

	end

	if ((PLUGIN.ClientSide && CLIENT) || (PLUGIN.ServerSide && SERVER)) then

		Msg("ASS Plugin -> " .. PLUGIN.Filename .. "\n")
		ASS_Debug( "ASS Plugin -> " .. PLUGIN.Filename .. " registered\n" )

		table.insert( Plugins, PLUGIN )

		if (PLUGIN.Registered) then
			PCallError( PLUGIN.Registered )
		end

	end
end

function ASS_LoadPlugins( DIR )

	DIR = DIR or "plugins"

	local luaFiles, folders = file.Find(DIR .. "/*", "LUA")

	for _, name in ipairs(luaFiles or {}) do

		if (string.EndsWith(name, ".lua")) then
			PLUGIN_FILENAME = DIR .. "/" .. name
			include( PLUGIN_FILENAME )
		end

	end

	for _, name in ipairs(folders or {}) do
		ASS_LoadPlugins( DIR .. "/" .. name )
	end

end

