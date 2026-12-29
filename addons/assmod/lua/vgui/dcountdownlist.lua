/////////////////////////////////////////
// © 2010-2020 D3luX - D3luX-Gaming    //
//    All rights reserved    		   //
/////////////////////////////////////////
// This material may not be  		   //
//   reproduced, displayed,  		   //
//  modified or distributed  		   //
// without the express prior 		   //
// written permission of the 		   //
//   the copyright holder.  		   //
//		D3luX-Gaming.com   			   //
/////////////////////////////////////////

// The list of countdowns and progress bars, in the top right corner of the screen

local PANEL = {}

function PANEL:Init()

	self.Panels = {}

end

// Gets the countdown or progress bar called NAME, and makes a new one if it doesn't exist yet.
// Countdowns without a name are always new.
function PANEL:GetNamedPanel( NAME, CLASS )

	if (NAME) then
		for k,v in ipairs(self.Panels) do
			if (v.Name == NAME) then return v end
		end
	end

	local newPanel = vgui.Create(CLASS, self)
	newPanel.Name = NAME
	table.insert(self.Panels, newPanel)

	return newPanel

end

function PANEL:AddCountdown( NAME, TEXT, DURATION )

	self:GetNamedPanel(NAME, "DCountDownPanel"):Reset(TEXT, DURATION)
	self:InvalidateLayout()

end

function PANEL:AddProgress( NAME, TEXT, MAX )

	self:GetNamedPanel(NAME, "DProgressPanel"):Reset(TEXT, MAX)
	self:InvalidateLayout()

end

function PANEL:IncProgress( NAME, CURRENT )

	for k,v in ipairs(self.Panels) do
		if (v.Name == NAME && v.Current) then
			v.Current = v.Current + (CURRENT || 1)
			break
		end
	end

end

function PANEL:RemoveCountdown( NAME )

	for k,v in ipairs(self.Panels) do
		if (v.Name == NAME) then
			v:Remove()
			table.remove(self.Panels, k)
			break
		end
	end

	self:InvalidateLayout()

end

function PANEL:Think()

	for k = #self.Panels, 1, -1 do

		local v = self.Panels[k]

		if (v:IsDone()) then
			v:Remove()
			table.remove(self.Panels, k)
			self:InvalidateLayout()
		end

	end

end

function PANEL:PerformLayout()

	local width = 0
	for k,v in ipairs(self.Panels) do
		width = math.max(width, v:GetContentWide())
	end

	local yPos = 0
	for k,v in ipairs(self.Panels) do
		v:SetPos( 0, yPos )
		v:SetWide( width )
		yPos = yPos + v:GetTall() + 2
	end

	self:SetSize( width, yPos )
	self:SetPos( ScrW() - width, 0 )

end

derma.DefineControl( "DCountDownList", "Countdown panel list", PANEL, "Panel" )
