

ASS_EnableDebug = false

if (CLIENT) then
	ASS_DebugFilename = "ass_debug_cl.txt"
elseif (SERVER) then
	ASS_DebugFilename = "ass_debug_sv.txt"
end

function ASS_Debug( msg )

	if (!ASS_EnableDebug) then return end

	file.Append(ASS_DebugFilename, tostring(msg))

end
