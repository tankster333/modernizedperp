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

function PANEL:Init()

	self.CurrentNotice = 0
	self.NoticeExpiry = 0
	self.Notices = {}

	self.Info = vgui.Create("DLabel", self)
	self.Info:SetFont("CloseCaption_Bold")
	self.Info:SetTextColor( Color( 40, 40, 40, 255 ) )

	self:SetAlpha(0)

end

function PANEL:AddNotice(NAME, TEXT, DURATION)

	for k,v in ipairs(self.Notices) do

		if (v.Name && v.Name == NAME) then
			v.Text = TEXT
			v.Duration = DURATION
			return
		end

	end

	table.insert( self.Notices, { Name = NAME, Text = TEXT, Duration = DURATION } );
	if (#self.Notices == 1) then
		self.NoticeExpiry = CurTime()
		self.CurrentNotice = 0
	end

end

function PANEL:RemoveNotice(NAME)
	for k,v in ipairs(self.Notices) do
		if (v.Name == NAME) then
			table.remove(self.Notices, k)
			return
		end
	end
end

function PANEL:PerformLayout()

	self.Info:SizeToContents()
	self.Info:SetPos( 8, 4 )

	local wid = 0
	if (IsValid(self.CountDownPanel)) then
		wid = self.CountDownPanel:GetWide() + 2
	end

	self:SetPos( 0, 0 )
	self:SetSize( ScrW() - wid, self.Info:GetTall() + 8 )

end

function PANEL:Think()

	if (CurTime() >= self.NoticeExpiry || self.CurrentNotice > #self.Notices) then

		if (self.CurrentNotice + 1 > #self.Notices) then
			// That was the last one, so hide for a while before starting over
			self.CurrentNotice = 0
			self.NoticeExpiry = CurTime() + 30
			self:AlphaTo( 0, 0.5 )
		else
			if (self.CurrentNotice == 0) then
				self:AlphaTo( 255, 0.5 )
			end

			self.CurrentNotice = self.CurrentNotice + 1
			self.NoticeExpiry = CurTime() + (self.Notices[self.CurrentNotice].Duration or 10)
		end

	end

	local notice = self.Notices[self.CurrentNotice]

	if (notice) then
		self.Info:SetText( ASS_FormatText( notice.Text ) )
		self:InvalidateLayout()
	end

end

function PANEL:Paint( w, h )

	derma.SkinHook( "Paint", "Menu", self, w, h )

end

derma.DefineControl( "DNoticePanel", "Notice panel", PANEL, "Panel" )
