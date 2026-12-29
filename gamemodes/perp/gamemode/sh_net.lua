--[[
    PERP Modern Networking Layer (sh_net.lua)
    Replaces deprecated GMod 12 umsg / usermessage (255-byte limit) with
    native Garry's Mod `net` library (64 KB payload limit) while preserving
    exact message order and data types across all gamemode channels.
]]

PERP = PERP or {}
PERP.Net = PERP.Net or {}

if SERVER then
    local activeRecipient = nil

    function PERP.Net.Start(channel, recipient)
        activeRecipient = recipient
        net.Start(channel)
    end

    function PERP.Net.WriteString(val)
        net.WriteString(tostring(val or ""))
    end

    function PERP.Net.WriteShort(val)
        local n = math.Round(tonumber(val) or 0)
        net.WriteInt(math.Clamp(n, -32768, 32767), 16)
    end

    function PERP.Net.WriteLong(val)
        local n = math.Round(tonumber(val) or 0)
        net.WriteInt(math.Clamp(n, -2147483648, 2147483647), 32)
    end

    function PERP.Net.WriteChar(val)
        local n = math.Round(tonumber(val) or 0)
        net.WriteInt(math.Clamp(n, -128, 127), 8)
    end

    function PERP.Net.WriteFloat(val)
        net.WriteFloat(tonumber(val) or 0)
    end

    function PERP.Net.WriteBool(val)
        net.WriteBool(tobool(val))
    end

    function PERP.Net.WriteEntity(val)
        if IsValid(val) then
            net.WriteEntity(val)
        else
            net.WriteEntity(NULL)
        end
    end

    function PERP.Net.WriteVector(val)
        net.WriteVector(isvector(val) and val or vector_origin)
    end

    function PERP.Net.WriteAngle(val)
        net.WriteAngle(isangle(val) and val or angle_zero)
    end

    function PERP.Net.WriteVectorNormal(val)
        net.WriteNormal(isvector(val) and val or vector_origin)
    end

    function PERP.Net.Send()
        local target = activeRecipient
        activeRecipient = nil

        if target == nil then
            net.Broadcast()
        else
            net.Send(target)
        end
    end
end

if CLIENT then
    local Reader = {}

    function Reader:ReadString()
        return net.ReadString()
    end

    function Reader:ReadShort()
        return net.ReadInt(16)
    end

    function Reader:ReadLong()
        return net.ReadInt(32)
    end

    function Reader:ReadChar()
        return net.ReadInt(8)
    end

    function Reader:ReadFloat()
        return net.ReadFloat()
    end

    function Reader:ReadBool()
        return net.ReadBool()
    end

    function Reader:ReadEntity()
        return net.ReadEntity()
    end

    function Reader:ReadVector()
        return net.ReadVector()
    end

    function Reader:ReadAngle()
        return net.ReadAngle()
    end

    function Reader:ReadVectorNormal()
        return net.ReadNormal()
    end

    PERP.Net.Reader = Reader

    function PERP.Net.Receive(channel, callback)
        net.Receive(channel, function(_len)
            callback(Reader)
        end)
    end
end
