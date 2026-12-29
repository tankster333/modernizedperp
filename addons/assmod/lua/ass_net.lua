--[[
    ASSmod Modern Networking Bridge (ass_net.lua)
    Uses Garry's Mod's native `net` library (via PERP.Net when loaded, or standalone).
]]

ASS_Net = ASS_Net or {}

if SERVER then
    local activeRecipient = nil

    function ASS_Net.Start(channel, recipient)
        activeRecipient = recipient
        net.Start(channel)
    end

    function ASS_Net.WriteString(val) net.WriteString(tostring(val or "")) end
    function ASS_Net.WriteShort(val)  net.WriteInt(math.Clamp(math.Round(tonumber(val) or 0), -32768, 32767), 16) end
    function ASS_Net.WriteLong(val)   net.WriteInt(math.Round(tonumber(val) or 0), 32) end
    function ASS_Net.WriteChar(val)   net.WriteInt(math.Clamp(math.Round(tonumber(val) or 0), -128, 127), 8) end
    function ASS_Net.WriteFloat(val)  net.WriteFloat(tonumber(val) or 0) end
    function ASS_Net.WriteBool(val)   net.WriteBool(tobool(val)) end
    function ASS_Net.WriteEntity(val) net.WriteEntity(IsValid(val) and val or NULL) end
    function ASS_Net.WriteVector(val) net.WriteVector(isvector(val) and val or vector_origin) end
    function ASS_Net.WriteAngle(val)  net.WriteAngle(isangle(val) and val or angle_zero) end

    function ASS_Net.Send()
        local target = activeRecipient
        activeRecipient = nil
        if target == nil then
            net.Broadcast()
        elseif istable(target) or IsValid(target) then
            net.Send(target)
        else
            -- The server console, or somebody who left before this was sent
            net.Abort()
        end
    end
end

if CLIENT then
    local Reader = {
        ReadString       = function() return net.ReadString() end,
        ReadShort        = function() return net.ReadInt(16) end,
        ReadLong         = function() return net.ReadInt(32) end,
        ReadChar         = function() return net.ReadInt(8) end,
        ReadFloat        = function() return net.ReadFloat() end,
        ReadBool         = function() return net.ReadBool() end,
        ReadEntity       = function() return net.ReadEntity() end,
        ReadVector       = function() return net.ReadVector() end,
        ReadAngle        = function() return net.ReadAngle() end,
        ReadVectorNormal = function() return net.ReadNormal() end,
    }

    function ASS_Net.Receive(channel, callback)
        net.Receive(channel, function()
            callback(Reader)
        end)
    end
end
