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

local PANEL = {}

// The skin asks for this when it paints a menu background
AccessorFunc( PANEL, "m_bDrawColumn", "DrawColumn", FORCE_BOOL )

local TextColor = Color( 40, 40, 40, 255 )

function PANEL:Init()

	self.StartTime = CurTime()
	self.Duration = 0

	self.Info = vgui.Create("DLabel", self)
	self.CountDown = vgui.Create("DLabel", self)

	for _, label in ipairs({ self.Info, self.CountDown }) do
		label:SetFont("CloseCaption_Bold")
		label:SetTextColor(TextColor)
	end

	self:SetAlpha( 0 )
	self:AlphaTo( 255, 1 )

end

function PANEL:Reset( TEXT, DURATION )

	self.StartTime = CurTime()
	self.Duration = DURATION
	self:SetInfo( TEXT, self:GetStatusText() )

end

function PANEL:SetInfo( TEXT, STATUS )

	self.Info:SetText( TEXT )
	self.Info:SizeToContents()
	self.CountDown:SetText( STATUS )
	self.CountDown:SizeToContents()

	self.Info:SetPos( 8, 4 )
	self.CountDown:SetPos( 8, self.Info:GetTall() + 8 )
	self:SetTall( self.Info:GetTall() + self.CountDown:GetTall() + 16 )

end

// The list makes all of its panels as wide as the widest one needs to be
function PANEL:GetContentWide()

	return math.max( self.Info:GetWide(), self.CountDown:GetWide() ) + 16

end

function PANEL:IsDone()

	return CurTime() > self.StartTime + self.Duration

end

function PANEL:GetStatusText()

	local time = string.FormattedTime( math.max( self.StartTime + self.Duration - CurTime(), 0 ) )
	return string.format( "%02i:%02i:%02i", time.h, time.m, time.s )

end

function PANEL:Think()

	local text = self:GetStatusText()
	if (text == self.CountDown:GetText()) then return end

	self.CountDown:SetText( text )
	self.CountDown:SizeToContents()

	if (self:GetContentWide() > self:GetWide()) then
		self:GetParent():InvalidateLayout()
	end

end

function PANEL:Paint( w, h )

	derma.SkinHook( "Paint", "Menu", self, w, h )

end

derma.DefineControl( "DCountDownPanel", "Countdown panel", PANEL, "Panel" )
