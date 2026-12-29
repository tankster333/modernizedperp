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

function PANEL:Init()

	self:SetSize( 300, 95 )
	self.Params = {}

	self.Text = vgui.Create("DTextEntry", self)
	self.Text:Dock(TOP)
	self.Text.OnEnter = function() self.OkButton:DoClick() end

	local buttons = vgui.Create("Panel", self)
	buttons:Dock(BOTTOM)
	buttons:SetTall(24)

	self.CancelButton = vgui.Create("DButton", buttons)
	self.CancelButton:SetText("Cancel")
	self.CancelButton:SetWide(70)
	self.CancelButton:Dock(RIGHT)
	self.CancelButton.DoClick = function(BTN) self:Close() end

	self.OkButton = vgui.Create("DButton", buttons)
	self.OkButton:SetText("Ok")
	self.OkButton:SetWide(70)
	self.OkButton:Dock(RIGHT)
	self.OkButton:DockMargin(0, 0, 8, 0)
	self.OkButton.DoClick = function(BTN) PCallError( self.OnOk, self, self.Text:GetValue(), unpack(self.Params) ) end

end

derma.DefineControl( "DTextEntryDialog", "A simple text entry dialog", PANEL, "DFrame" )

// Calls FUNCTION( dialog, text, ... ) when you press Ok. It's up to FUNCTION to close the dialog.
function PromptForText( TITLE, DEFAULT, FUNCTION, ... )

	local TE = vgui.Create("DTextEntryDialog")
	TE.Text:SetText( DEFAULT or "" )
	TE.OnOk = FUNCTION
	TE.Params = {...}
	TE:SetTitle(TITLE)
	TE:Center()
	TE:MakePopup()

	return TE

end

/*
concommand.Add("text_entry_test",
		function()

			PromptForText("Put some text", "Hello",
				function(DLG, TEXT, PARAM)
					Msg("Text is " .. TEXT .. " param is " .. PARAM .. "\n")
					DLG:Close()
				end,
				10
				)


		end
	)
*/
