

radar = {}
local playermeta = FindMetaTable("Player")

function playermeta:AddRadarPoint(strID, vPos, strText, tblColor)
	PERP.Net.Start("AddRadarPoint", self)
		PERP.Net.WriteString(strID)
		PERP.Net.WriteVector(vPos)
		PERP.Net.WriteString(strText)
		PERP.Net.WriteShort(tblColor.r)
		PERP.Net.WriteShort(tblColor.g)
		PERP.Net.WriteShort(tblColor.b)
		PERP.Net.WriteShort(tblColor.a)
	PERP.Net.Send()
end

function playermeta:RemoveRadarPoint(strID)
	PERP.Net.Start("RemoveRadarEntry", self)
		PERP.Net.WriteString(strID)
	PERP.Net.Send()
end

local tblAlerts = {}
function radar.AddAlertTeam(strID, tblTeam, vPos, strText, tblColor)
	for k,v in pairs(player.GetAll()) do
		if(table.HasValue(tblTeam, v:Team())) then
			v:AddRadarPoint(strID, vPos, strText, tblColor)
		end
	end
	
	tblAlerts[strID] = {tblTeam, vPos, strText, tblColor}
end

function radar.RemoveAlert(strID)
	local tbl = tblAlerts[strID]
	if(tbl) then
		for k,v in pairs(player.GetAll()) do
			if(table.HasValue(tbl[1], v:Team())) then
				v:RemoveRadarPoint(strID)
			end
		end
	end
end