

function GM.FetchOrganizationData ( orgID )
	if (GAMEMODE.OrganizationMembers[orgID]) then return; end
	
	Msg("Loading Organization ID #" .. orgID .. "...\n");
	
	PERP.DB.Query("SELECT `name`, `motd`, `owner` FROM `perp_organization` WHERE `id`='" .. orgID .. "' LIMIT 1", function ( orgInfo )
		if (orgInfo[1] && orgInfo[1][1]) then
			local name = orgInfo[1][1];
			local motd = orgInfo[1][2];
			local ownerID = orgInfo[1][3];
			
			PERP.DB.Query("SELECT `rp_name_first`, `rp_name_last` FROM `perp_users` WHERE `id`='" .. ownerID .. "' LIMIT 1", function ( ownerInfo ) 
				local ownerName = "ERROR";
				
				if (ownerInfo[1] && ownerInfo[1][1]) then
					ownerName = ownerInfo[1][1] .. " " .. ownerInfo[1][2];
				end
				
				GAMEMODE.OrganizationData[orgID] = {name, motd, ownerName, ownerID};
			end);
		else
			GAMEMODE.OrganizationData[orgID] = {"ERROR", "Error fetching organization data.", "ERROR", 0};
		end
	end);
	
	GAMEMODE.OrganizationMembers[orgID] = {};
	PERP.DB.Query("SELECT `rp_name_first`, `rp_name_last`, `uid` FROM `perp_users` WHERE `organization`='" .. orgID .. "'", function ( memData )
		if (memData[1]) then
			for k, v in pairs(memData) do
				table.insert(GAMEMODE.OrganizationMembers[orgID], {v[1] .. " " .. v[2], v[3]});
			end
		end
	end);
end

function GM.RequestOrganizationData ( Player, Cmd, Args )
	if (!Args[1]) then return; end
	
	Player.sentROD = Player.sentROD or {};
	
	local orgID = tonumber(Args[1]);
	
	if (Player.sentROD[orgID]) then return; end
		
	if (GAMEMODE.OrganizationData[orgID] && GAMEMODE.OrganizationMembers[orgID][1]) then
		Player.sentROD[orgID] = true;
	
		PERP.Net.Start("perp_rod", Player);
			PERP.Net.WriteShort(orgID);
			PERP.Net.WriteString(GAMEMODE.OrganizationData[orgID][1]);
			PERP.Net.WriteString(GAMEMODE.OrganizationData[orgID][2]);
			PERP.Net.WriteString(GAMEMODE.OrganizationData[orgID][3]);
			PERP.Net.WriteBool(GAMEMODE.OrganizationData[orgID][4] == Player.SMFID);
		PERP.Net.Send();
		
		for k, v in pairs(GAMEMODE.OrganizationMembers[orgID]) do
			timer.Simple(k * .1, 	function ( )
										if (Player && IsValid(Player)) then
											PERP.Net.Start("perp_rod_m", Player);
												PERP.Net.WriteShort(orgID);
												PERP.Net.WriteString(v[1]);
												PERP.Net.WriteString(v[2]);
											PERP.Net.Send();
										end
									end);
		end
	else
		GAMEMODE.FetchOrganizationData(orgID);
		
		PERP.Net.Start("perp_rod", Player);
			PERP.Net.WriteShort(orgID);
			PERP.Net.WriteString("fa");
			PERP.Net.WriteString("Loading...");
			PERP.Net.WriteString("Loading...");
			PERP.Net.WriteBool(false);
		PERP.Net.Send();
	end
end
concommand.Add("perp_rod", GM.RequestOrganizationData);

function GM.RequestSimpleOrganizationData ( Player, Cmd, Args )
	if (!Args[1]) then return; end
	
	local orgID = tonumber(Args[1]);
		
	if (GAMEMODE.OrganizationData[orgID]) then
		PERP.Net.Start("perp_srod", Player);
			PERP.Net.WriteShort(orgID);
			PERP.Net.WriteString(GAMEMODE.OrganizationData[orgID][1]);
		PERP.Net.Send();
	else
		GAMEMODE.FetchOrganizationData(orgID);
		
		PERP.Net.Start("perp_srod", Player);
			PERP.Net.WriteShort(orgID);
			PERP.Net.WriteString("fa");
		PERP.Net.Send();
	end
end
concommand.Add("perp_srod", GM.RequestSimpleOrganizationData);

function GM.UpdateOrganizationData ( Player, Cmd, Args )
	if (!Args[1] || !Args[2]) then return; end
	
	local playerOrg = Player:GetUMsgInt("org", 0);
	
	if (playerOrg == 0) then return; end
	if (!GAMEMODE.OrganizationData[playerOrg]) then return; end
	if (tostring(GAMEMODE.OrganizationData[playerOrg][4]) != tostring(Player.SMFID)) then return; end
	
	local oldName = GAMEMODE.OrganizationData[playerOrg][1];
	local oldMOTD = GAMEMODE.OrganizationData[playerOrg][2];
	
	local newName = Args[1];
	local newMOTD = Args[2];
	
	if (string.len(newName) > 20) then newName = string.sub(newName, 1, 20); end
	
	GAMEMODE.OrganizationData[playerOrg][1] = newName;
	GAMEMODE.OrganizationData[playerOrg][2] = newMOTD;
	
	PERP.DB.Query("UPDATE `perp_organization` SET `name`='" .. PERP.DB.Escape(newName) .. "', `motd`='" .. PERP.DB.Escape(newMOTD) .. "' WHERE `id`='" .. playerOrg .. "' LIMIT 1");
	
	if (oldName != newName) then
		PERP.Net.Start("perp_srod");
			PERP.Net.WriteShort(playerOrg);
			PERP.Net.WriteString(newName);
		PERP.Net.Send();
	end
	
	if (newMOTD != oldMOTD) then
		for k, v in pairs(player.GetAll()) do
			if (v.sentROD && v.sentROD[playerOrg]) then				
				PERP.Net.Start("perp_rod", v);
					PERP.Net.WriteShort(playerOrg);
					PERP.Net.WriteString(GAMEMODE.OrganizationData[playerOrg][1]);
					PERP.Net.WriteString(GAMEMODE.OrganizationData[playerOrg][2]);
					PERP.Net.WriteString(GAMEMODE.OrganizationData[playerOrg][3]);
					PERP.Net.WriteBool(GAMEMODE.OrganizationData[playerOrg][4] == v.SMFID);
				PERP.Net.Send();
			end
		end
	end
	
	Player:Notify("Changes successfully saved.");
end
concommand.Add("perp_o_c", GM.UpdateOrganizationData);

function GM.InviteToOrganization ( Player, Cmd, Args )
	if (!Args[1]) then return; end
	
	local playerOrg = Player:GetUMsgInt("org", 0);
	
	if (playerOrg == 0) then return; end
	if (!GAMEMODE.OrganizationData[playerOrg]) then return; end
	if (tostring(GAMEMODE.OrganizationData[playerOrg][4]) != tostring(Player.SMFID)) then return; end
	
	local sPlayer;
	for k, v in pairs(player.GetAll()) do
		if (tostring(v:UniqueID()) == Args[1]) then
			sPlayer = v;
		end
	end
	
	if (!sPlayer) then return; end
	if (sPlayer:GetUMsgInt("org", 0) != 0) then return; end
	
	sPlayer.invitedTo = playerOrg;
	sPlayer.invitedBy = Player;
	
	PERP.Net.Start("perp_invite", sPlayer);
		PERP.Net.WriteString(GAMEMODE.OrganizationData[playerOrg][1]);
	PERP.Net.Send();
end
concommand.Add("perp_o_i", GM.InviteToOrganization);

function GM.KickFromOrganization ( Player, Cmd, Args )
	if (!Args[1]) then return; end
	
	local playerOrg = Player:GetUMsgInt("org", 0);
	
	if (playerOrg == 0) then return; end
	if (!GAMEMODE.OrganizationData[playerOrg]) then return; end
	if (tostring(GAMEMODE.OrganizationData[playerOrg][4]) != tostring(Player.SMFID)) then return; end
	
	local sPlayer;
	for k, v in pairs(player.GetAll()) do
		if (tostring(v:UniqueID()) == Args[1]) then
			sPlayer = v;
		end
	end
	
	if (!sPlayer) then return; end
	if (sPlayer:GetUMsgInt("org", 0) != playerOrg) then return; end
	
	sPlayer:Notify("You have been kicked out of " .. GAMEMODE.OrganizationData[playerOrg][1] .. ".");
	sPlayer:SetUMsgInt("org", nil);
	
	PERP.DB.Query("UPDATE `perp_users` SET `organization`='0' WHERE `id`='" .. sPlayer.SMFID .. "'");
	
	for k, v in pairs(player.GetAll()) do
		if (v.sentROD && v.sentROD[playerOrg]) then			
			PERP.Net.Start("perp_rod_c", v);
				PERP.Net.WriteShort(playerOrg);
				PERP.Net.WriteString(sPlayer:UniqueID());
			PERP.Net.Send();
		end
	end
end
concommand.Add("perp_o_r", GM.KickFromOrganization);

function GM.AcceptInvitation ( Player )
	if (Player:GetUMsgInt("org", 0) != 0) then return; end
	if (!Player.invitedTo || !Player.invitedBy) then return; end
	
	Player:SetUMsgInt("org", Player.invitedTo);
	
	if (Player.invitedBy && IsValid(Player.invitedBy)) then
		Player.invitedBy:Notify(Player:Nick() .. " has accepted your invitation.");
	end
	
	PERP.DB.Query("UPDATE `perp_users` SET `organization`='" .. Player.invitedTo .. "' WHERE `id`='" .. Player.SMFID .. "'");
	
	for k, v in pairs(player.GetAll()) do
		if (v.sentROD && v.sentROD[Player.invitedTo]) then			
			PERP.Net.Start("perp_rod_m", v);
				PERP.Net.WriteShort(Player.invitedTo);
				PERP.Net.WriteString(Player:GetRPName());
				PERP.Net.WriteString(Player:UniqueID());
			PERP.Net.Send();
		end
	end
	
	Player.invitedTo = nil;
	Player.invitedBy = nil;
end
concommand.Add("perp_o_a", GM.AcceptInvitation);

function GM.NewOrganization ( Player )
	if (Player:GetCash() < 5000) then return; end
	Player:TakeCash(5000);
	
	PERP.DB.Query("INSERT INTO `perp_organization` (`name`, `motd`, `owner`) VALUES ('New Organization', 'No Current MOTD', '" .. Player.SMFID .. "')", function ( d )
		PERP.DB.Query("SELECT `id` FROM `perp_organization` WHERE `owner`='" .. Player.SMFID .. "' LIMIT 1", function ( data ) 
			if (data[1] && data[1][1]) then
				Player:SetUMsgInt("org", tonumber(data[1][1]));
				PERP.DB.Query("UPDATE `perp_users` SET `organization`='" .. data[1][1] .. "' WHERE `id`='" .. Player.SMFID .. "' LIMIT 1");
				GAMEMODE.FetchOrganizationData(tonumber(data[1][1]))
			end
		end);
	end);
end
concommand.Add("perp_o_n", GM.NewOrganization);

function GM.LeaveOrganization ( Player )
	if (Player:GetUMsgInt("org", 0) == 0) then return; end
	
	local orgID = Player:GetUMsgInt("org", 0);
	
	if (!GAMEMODE.OrganizationData[orgID]) then return; end
	
	if (tostring(Player.SMFID) == tostring(GAMEMODE.OrganizationData[orgID][4])) then		
		for k, v in pairs(player.GetAll()) do
			if (v:GetUMsgInt("org", 0) == orgID) then
				if (v != Player) then
					v:Notify(GAMEMODE.OrganizationData[orgID][1] .. " has been disbaned.");
				end
				
				v:SetUMsgInt("org", 0);
			end
		end
		
		PERP.DB.Query("UPDATE `perp_users` SET `organization`='0' WHERE `organization`='" .. orgID .. "'");
		PERP.DB.Query("DELETE FROM `perp_organization` WHERE `id`='" .. orgID .. "'");
	else		
		Player:SetUMsgInt("org", 0);
		PERP.DB.Query("UPDATE `perp_users` SET `organization`='0' WHERE `id`='" .. Player.SMFID .. "'");
		
		for k, v in pairs(player.GetAll()) do
			if (v.sentROD && v.sentROD[orgID]) then			
				PERP.Net.Start("perp_rod_c", v);
					PERP.Net.WriteShort(orgID);
					PERP.Net.WriteString(Player:UniqueID());
				PERP.Net.Send();
			end
		end
	end
end
concommand.Add("perp_o_q", GM.LeaveOrganization);