local PLUGIN = {}

PLUGIN.Name = "Teleport"
PLUGIN.Author = "Who knows"
PLUGIN.Date = "15th March 2011"
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = true
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2

if (SERVER) then

	ASS_NewLogLevel("ASS_ACL_TELEPORT")

	// These all work from where the admin is, so the server console can't use them
	local function CanTeleport( PLAYER, LEVEL )

		if (IsValid(PLAYER) && PLAYER:HasLevel(LEVEL)) then return true end

		ASS_MessagePlayer( PLAYER, "Access Denied!")
		return false

	end

	local function MovePlayer( PLAYER, POS )

		if (PLAYER:InVehicle()) then PLAYER:ExitVehicle() end

		PLAYER:SetPos( POS )
		PLAYER:SetLocalVelocity( vector_origin )

	end

	function PLUGIN.BringToTarget( PLAYER, CMD, ARGS )

		if (!CanTeleport(PLAYER, ASS_LVL_ADMIN)) then return end

		local TO_TPTOT = ASS_FindTarget(PLAYER, ARGS[1], true)
		if (!TO_TPTOT) then return end

		if (ASS_RunPluginFunction( "AllowPlayerKill", true, PLAYER, TO_TPTOT )) then

			local trace = {}
			trace.start = PLAYER:GetShootPos()
			trace.endpos = PLAYER:GetShootPos() + PLAYER:GetAimVector() * 99999
			trace.filter = PLAYER
			local tr = util.TraceLine( trace )

			MovePlayer( TO_TPTOT, tr.HitPos - PLAYER:GetAimVector( ) * 50 + Vector( 0, 0, 15 ) ) -- So they don't get stuck in the wall

			ASS_LogAction( PLAYER, ASS_ACL_TELEPORT, "teleported "..ASS_FullNick(TO_TPTOT).." to their target." )

		end

	end
	concommand.Add("ASS_BringToTarget", PLUGIN.BringToTarget)
	concommand.Add("ASS_TeleportToTarget", PLUGIN.BringToTarget)

	-- Code from ULX so thank Megiddo for this. This is so players don't get stuck in the world when you teleport them
	local function playerSend( from, to, force )
		if not to:IsInWorld() and not force then return false end -- No way we can do this one

		local yawForward = to:EyeAngles().yaw
		local directions = { -- Directions to try
			math.NormalizeAngle( yawForward - 180 ), -- Behind first
			math.NormalizeAngle( yawForward + 90 ), -- Right
			math.NormalizeAngle( yawForward - 90 ), -- Left
			yawForward, -- Front
		}

		local t = {}
		t.start = to:GetPos() + Vector( 0, 0, 15 ) -- Move them up a bit so they can travel across the ground
		t.filter = { to, from }

		for _, yaw in ipairs( directions ) do
			t.endpos = to:GetPos() + Angle( 0, yaw, 0 ):Forward() * 47 -- (33 is player width, this is sqrt( 33^2 * 2 ))

			local tr = util.TraceEntity( t, from )
			if not tr.Hit then return tr.HitPos end
		end

		-- No place found
		if force then
			return to:GetPos() + Angle( 0, directions[ 1 ], 0 ):Forward() * 47
		end

		return false
	end

	function PLUGIN.BringToMe( PLAYER, CMD, ARGS )

		if (!CanTeleport(PLAYER, ASS_LVL_ADMIN)) then return end

		local TO_BRING = ASS_FindTarget(PLAYER, ARGS[1])
		if (!TO_BRING) then return end

		if (ASS_RunPluginFunction( "AllowPlayerKill", true, PLAYER, TO_BRING )) then

			local newpos = playerSend( TO_BRING, PLAYER, TO_BRING:GetMoveType() == MOVETYPE_NOCLIP )

			if not newpos then
				ASS_MessagePlayer(PLAYER, "Can't find a place to put "..TO_BRING:Nick().."!")
				return
			end

			MovePlayer( TO_BRING, newpos )
			TO_BRING:SetEyeAngles( (PLAYER:GetPos() - newpos):Angle() )

			ASS_LogAction( PLAYER, ASS_ACL_TELEPORT, "brought "..ASS_FullNick(TO_BRING).." to them" )

		end

	end
	concommand.Add("ASS_BringToMe", PLUGIN.BringToMe)


	function PLUGIN.TeleportTo( PLAYER, CMD, ARGS )

		if (!CanTeleport(PLAYER, ASS_LVL_MOD)) then return end

		// Anybody who can teleport can go to anybody, so this one doesn't compare ranks
		local TO_TPTO = ASS_FindPlayer(ARGS[1])

		if (!TO_TPTO || TO_TPTO == PLAYER) then

			ASS_MessagePlayer(PLAYER, "Player not found!")
			return

		end

		if (ASS_RunPluginFunction( "AllowPlayerKill", true, PLAYER, TO_TPTO )) then

			local newpos = playerSend( PLAYER, TO_TPTO, PLAYER:GetMoveType() == MOVETYPE_NOCLIP )

			if not newpos then
				ASS_MessagePlayer(PLAYER, "Can't find a place to put yourself! Get in noclip.")
				return
			end

			MovePlayer( PLAYER, newpos )
			PLAYER:SetEyeAngles( (TO_TPTO:GetPos() - newpos):Angle() )

			ASS_LogAction( PLAYER, ASS_ACL_TELEPORT, "teleported to "..ASS_FullNick(TO_TPTO) )

		end

	end
	concommand.Add("ASS_TeleportTo", PLUGIN.TeleportTo)

end

if (CLIENT) then

	function PLUGIN.BringToTarget(PLAYER)

		if (!PLAYER:IsValid()) then return end

		RunConsoleCommand( "ASS_BringToTarget", PLAYER:UniqueID() )

	end

	function PLUGIN.BringToMe(PLAYER)

		if (!PLAYER:IsValid()) then return end

		RunConsoleCommand( "ASS_BringToMe", PLAYER:UniqueID() )

	end

	function PLUGIN.TeleportTo(PLAYER)

		if (!PLAYER:IsValid()) then return end

		RunConsoleCommand( "ASS_TeleportTo", PLAYER:UniqueID() )

	end

	function PLUGIN.BuildMenuA(NEWMENU)

		ASS_PlayerMenu( NEWMENU, {"IncludeLocalPlayer", "IncludeAll"}, PLUGIN.BringToTarget  )

	end

	function PLUGIN.BuildMenuB(NEWMENU)

		ASS_PlayerMenu( NEWMENU, {"IncludeAll"}, PLUGIN.BringToMe  )

	end

	function PLUGIN.BuildMenuC(NEWMENU)

		ASS_PlayerMenu( NEWMENU, {}, PLUGIN.TeleportTo  )

	end

	function PLUGIN.AddMenu(DMENU)

		DMENU:AddSubMenu( "Bring To My Target" , nil, PLUGIN.BuildMenuA)
		DMENU:AddSubMenu( "Bring To Me" , nil, PLUGIN.BuildMenuB)
		DMENU:AddSubMenu( "Teleport To" , nil, PLUGIN.BuildMenuC)

	end

end

ASS_RegisterPlugin(PLUGIN)
