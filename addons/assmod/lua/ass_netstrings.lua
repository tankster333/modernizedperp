--[[
    ASSmod Modern Network String Registry (ass_netstrings.lua)
    Pre-registers every ASSmod net channel for Garry's Mod `net` library.
]]

-- Client to server
util.AddNetworkString("ASS_Rcon")

-- Server to client
util.AddNetworkString("ASS_BannedPlayer")
util.AddNetworkString("ASS_BeginProgress")
util.AddNetworkString("ASS_Countdown")
util.AddNetworkString("ASS_EndProgress")
util.AddNetworkString("ASS_IncProgress")
util.AddNetworkString("ASS_MapListDone")
util.AddNetworkString("ASS_MapListInit")
util.AddNetworkString("ASS_MapListItem")
util.AddNetworkString("ASS_NamedCountdown")
util.AddNetworkString("ASS_NamedNotice")
util.AddNetworkString("ASS_Notice")
util.AddNetworkString("ASS_RawNotice")
util.AddNetworkString("ASS_RemoveCountdown")
util.AddNetworkString("ASS_RemoveNotice")
util.AddNetworkString("ASS_ShowBannedPlayerGUI")
