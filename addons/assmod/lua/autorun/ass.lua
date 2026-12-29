if (SERVER) then
	AddCSLuaFile("ass_net.lua")
	include("ass_net.lua")
	include("ass_netstrings.lua")

	-- Database initialization is handled by PERP.DB (MySQLOO v9 / SQLite) in sv_database.lua
	include("ass_server.lua")

	concommand.Add("preload", function(pl)
		if (!pl:IsOwner()) then
			ASS_MessagePlayer(pl, "Access Denied!")
			return
		end
		RunConsoleCommand("changelevel", game.GetMap())
	end)
elseif (CLIENT) then
	include("ass_net.lua")
	include("ass_client.lua")
end
