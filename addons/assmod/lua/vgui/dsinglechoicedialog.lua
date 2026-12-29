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

	self:SetSize( 350, 320 )

	self.CancelButton = vgui.Create("DButton", self)
	self.CancelButton:SetText("Close")
	self.CancelButton:Dock(BOTTOM)
	self.CancelButton.DoClick = function(BTN) self:Close() end

	self.List = vgui.Create("DScrollPanel", self)
	self.List:Dock(FILL)
	self.List:DockMargin(0, 0, 0, 5)

end

function PANEL:AddItem( TEXT, FUNCTION )

	local item = vgui.Create("DButton")
	item:SetText( TEXT )
	item:Dock(TOP)
	item:DockMargin(0, 0, 0, 2)
	item.DoClick = FUNCTION
	self.List:AddItem(item)

	return item

end

function PANEL:RemoveItem(BTN)

	BTN:Remove()
	self.List:InvalidateLayout()

end

derma.DefineControl( "DSingleChoiceDialog", "A simple list dialog", PANEL, "DFrame" )

// SELECTION is a list of tables with a Text in them. When you click on one of those, this calls
// FUNCTION( dialog, table, ... ), and dialog.Selection is the button that you clicked on.
function PromptForChoice( TITLE, SELECTION, FUNCTION, ... )

	local params = {...}

	local TE = vgui.Create("DSingleChoiceDialog")
	TE:SetTitle(TITLE)
	TE:SetBackgroundBlur( true )

	for k,v in ipairs(SELECTION) do
		TE:AddItem( v.Text, function(BTN)
			TE.Selection = BTN
			PCallError( FUNCTION, TE, v, unpack(params) )
		end )
	end

	TE:Center()
	TE:MakePopup()

	return TE

end

/*
concommand.Add("list_entry_test",
		function()

			local test_items = {
				{	Text = "Hello", 	OtherData = 12		},
				{	Text = "Hello 2", 	OtherData = 113		},
				{	Text = "Hello 3", 	OtherData = "A"		},
				{	Text = "Hello 4", 	OtherData = "Ban"	},
			}

			PromptForChoice("Select something", test_items,
				function(DLG, ITEM, PARAM)
					Msg("Text is " .. ITEM.Text .. " param is " .. PARAM .. "\n")
					DLG:Close()
				end,
				99
				)


		end
	)
*/
