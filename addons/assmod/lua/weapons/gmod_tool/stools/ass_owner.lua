TOOL.Category		= "ASSmod"
TOOL.Name		= "#tool.ass_owner.name"
TOOL.Command		= nil
TOOL.ConfigName		= ""

// Add Default Language translation (saves adding it to the txt files)
if ( CLIENT ) then

	language.Add( "tool.ass_owner.name", "Set Owner" )
	language.Add( "tool.ass_owner.desc", "Sets the owner of an item for ASSmod prop protection" )
	language.Add( "tool.ass_owner.0", "Left click to take ownership, Right click to release ownership" )

end

function TOOL:LeftClick( trace )
	if !IsValid(trace.Entity) then return false end
	if trace.Entity:IsPlayer() then return false end
	if CLIENT then return true end
	if !ASS_PP_GetOwner || !ASS_PP_SetOwner || !ASS_MessagePlayer then return false end

	local owner = ASS_PP_GetOwner( trace.Entity )

	if (IsValid(owner)) then
		if (owner != self:GetOwner()) then
			ASS_MessagePlayer(self:GetOwner(),"Item is already owned by " .. owner:Nick() )
		else
			ASS_MessagePlayer(self:GetOwner(),"You already own this item!" )
		end
		return false
	end

	ASS_PP_SetOwner(self:GetOwner(),trace.Entity )
	ASS_MessagePlayer(self:GetOwner(),"You now own this item" )

	return true
end

function TOOL:RightClick( trace )
	if !IsValid(trace.Entity) then return false end
	if trace.Entity:IsPlayer() then return false end
	if CLIENT then return true end
	if !ASS_PP_GetOwner || !ASS_PP_SetOwner || !ASS_MessagePlayer then return false end

	local owner = ASS_PP_GetOwner( trace.Entity )

	if (IsValid(owner) && owner != self:GetOwner()) then
		ASS_MessagePlayer(self:GetOwner(),"You do not own this item" )
		return false
	end

	ASS_PP_SetOwner(NULL, trace.Entity )
	ASS_MessagePlayer(self:GetOwner(),"Item is now not owned" )

	return true
end

function TOOL.BuildCPanel( CPanel )

	CPanel:Help( "#tool.ass_owner.desc" )

end
