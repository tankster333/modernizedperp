

local Side = SERVER and "server" or "client"

function ASS_ConfigFilename()

	return "ass_config_" .. Side .. ".json"

end

// Older versions of ASSmod stored the config as KeyValues in this file
local OldFilename = "ass_config_" .. Side .. ".txt"

function ASS_WriteConfig()

	file.Write( ASS_ConfigFilename(), util.TableToJSON( ASS_Config, true ) )

end

// KeyValues turn the indices of a list into strings, so turn them back into numbers
local function FixTable( t )

	local new = {}
	for k,v in pairs(t) do
		new[tonumber(k) or k] = v
	end
	return new

end

local function ReadOldConfig()

	local cfg = util.KeyValuesToTable( file.Read( OldFilename, "DATA" ) or "" )
	if (!istable(cfg) || table.IsEmpty(cfg)) then return nil end

	for k,v in pairs(cfg) do
		if (istable(v)) then
			cfg[k] = FixTable(v)
		end
	end

	return cfg

end

function ASS_ReadConfig()

	local cfg = nil

	if (file.Exists( ASS_ConfigFilename(), "DATA" )) then

		cfg = util.JSONToTable( file.Read( ASS_ConfigFilename(), "DATA" ) or "" )

		if (!cfg) then
			// Leave the file alone, so that a typo in it doesn't cost anybody their settings
			ErrorNoHalt( "[ASSmod] data/" .. ASS_ConfigFilename() .. " isn't valid JSON, using the default config\n" )
			return
		end

	elseif (file.Exists( OldFilename, "DATA" )) then

		cfg = ReadOldConfig()

	end

	// Anything that's missing keeps its value from the default config
	for k,v in pairs(cfg or {}) do
		ASS_Config[k] = v
	end

	if (!file.Exists( ASS_ConfigFilename(), "DATA" )) then
		ASS_WriteConfig()
	end

end


ASS_Config = {}
IncludeSharedFile("ass_default_config.lua")
ASS_DefaultConfig = table.Copy(ASS_Config)
ASS_ReadConfig()
