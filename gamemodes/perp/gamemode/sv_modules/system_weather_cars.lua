Msg("Loading pimpmyride module (optional)... ");
local hasPimpMyRide = pcall(require, "pimpmyride") and (FindMetaTable("Vehicle").GetWheelMaterial ~= nil);

if (hasPimpMyRide) then
	Msg("done!\n");
else
	Msg("using native GLua vehicle traction fallback!\n");
end

local function handleCarWheelMaterials ( )
	for k, v in pairs(ents.FindByClass("prop_vehicle_jeep")) do
		if (IsValid(v) && IsValid(v:GetDriver()) && v.vehicleTable) then
			local shouldHaveMat;
			if (GAMEMODE.SnowOnGround or v.TiresBroken) then
				local defaultCar = v.vehicleTable.DefaultIceFriction or 0.5;
				local addedForLevel = math.Clamp((defaultCar + ((v:GetDriver():GetLevel(SKILL_DRIVING) - 1) / 10)) * 10, 1, 20);
				if (v.TiresBroken) then
					addedForLevel = 10;
				end
				if (addedForLevel < 10) then addedForLevel = "0" .. math.floor(addedForLevel); end

				shouldHaveMat = "perp2_ice_" .. addedForLevel;
			elseif (v.defaultMaterialSet) then
				shouldHaveMat = v.defaultMaterialSet;
			end

			if (hasPimpMyRide && v.GetWheelMaterial && v.SetWheelMaterial) then
				if (!v.defaultMaterialSet) then
					v.defaultMaterialSet = v:GetWheelMaterial(0);
				end

				if (shouldHaveMat && v:GetWheelMaterial(0) != shouldHaveMat) then
					v:SetWheelMaterial(0, shouldHaveMat);
					v:SetWheelMaterial(1, shouldHaveMat);
					v:SetWheelMaterial(2, shouldHaveMat);
					v:SetWheelMaterial(3, shouldHaveMat);
				end
			else
				-- Pure Modern GLua fallback: adjust physics surface material when snow or popped tires active
				local phys = v:GetPhysicsObject();
				if (IsValid(phys)) then
					local targetPhysMat = (GAMEMODE.SnowOnGround or v.TiresBroken) and "ice" or "jeeptire";
					if (v._perpPhysMat != targetPhysMat) then
						v._perpPhysMat = targetPhysMat;
						phys:SetMaterial(targetPhysMat);
					end
				end
			end
		end
	end
end
hook.Add("Think", "handleCarWheelMaterials", handleCarWheelMaterials);
