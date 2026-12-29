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

// Looks just like a countdown, but it goes up to a number instead of down to a time

local PANEL = {}

function PANEL:Init()

	self.Current = 0
	self.Max = 1

end

function PANEL:Reset( TEXT, MAX )

	self.Max = MAX
	self.Current = 0
	self:SetInfo( TEXT, self:GetStatusText() )

end

function PANEL:IsDone()

	return self.Current >= self.Max

end

function PANEL:GetStatusText()

	return string.format( "%d / %d        %d%%", self.Current, self.Max, (self.Current / self.Max) * 100 )

end

derma.DefineControl( "DProgressPanel", "Progress panel", PANEL, "DCountDownPanel" )
