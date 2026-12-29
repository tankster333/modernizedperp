local PLUGIN = {}

PLUGIN.Name = "Theater"
PLUGIN.Author = "RedMist"
PLUGIN.Date = "6/14/2012"
PLUGIN.Filename = PLUGIN_FILENAME
PLUGIN.ClientSide = true
PLUGIN.ServerSide = true
PLUGIN.APIVersion = 2
PLUGIN.Gamemodes = {}

if (CLIENT) then

	local Providers = {
		"StaticWeb",
		"auto-detect",
		"Flash",
		"justin.tv",
		"YouTube",
		"Livestream",
		"Hulu",
		"MP3",
		"Image",
		"Shoutcast",
		"FlashVideo",
		"Vimeo",
	}

	local lastURL = ""
	local lastProvider = "auto-detect"

	function PLUGIN.TDerma()
		local TPanel = vgui.Create( "DFrame" )
		TPanel:SetSize( 300, 200 )
		TPanel:Center()
		TPanel:SetTitle( "Theater Control" )
		TPanel:SetDraggable( false )
		TPanel:MakePopup()

		local function AddRow(class, text)
			local row = vgui.Create(class, TPanel)
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, 4)
			row:SetText(text)
			return row
		end

		AddRow("DLabel", "Provider:")

		local PList = AddRow("DComboBox", "")
		PList:SetSortItems(false)
		for _, name in ipairs(Providers) do
			PList:AddChoice(name, nil, name == lastProvider)
		end
		function PList:OnSelect(index,value,data)
			lastProvider = value;
		end

		AddRow("DLabel", "Video Link:")

		local EnterURL = AddRow("DTextEntry", lastURL)

		local Play = AddRow("DButton", "Play")
		Play.DoClick = function()
			lastURL = EnterURL:GetValue()
			RunConsoleCommand("playx_open", lastURL, lastProvider)
		end

		local Stop = AddRow("DButton", "Stop")
		Stop.DoClick = function()
			RunConsoleCommand("playx_close")
		end
	end

	// All of this controls the PlayX addon, so it's only there if the server has that
	concommand.Add("print_providers", function()
		if (!PlayX) then Msg("PlayX isn't installed\n") return end

		local options = {
			["StaticWeb"] = {["playx_provider"] = ""}
		}

		for id, name in pairs(PlayX.Providers) do
			options[name] = {["playx_provider"] = id}
		end
		PrintTable(options)
	end)

	function PLUGIN.AddMenu(TMENU)
		if (!PlayX) then return end

		TMENU:AddOption("Theater...", PLUGIN.TDerma):SetImage( "icon16/film.png" )
	end

end

ASS_RegisterPlugin(PLUGIN)
