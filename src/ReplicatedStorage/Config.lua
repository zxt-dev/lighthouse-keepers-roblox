-- Shared settings for hub and game.
-- Make a ModuleScript in ReplicatedStorage named "Config" and paste this in.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = {}

-- Studio testing: set to "Hub" or "Game" to force one side. Leave as nil for automatic.
Config.DEV_FORCE_MODE = nil

Config.GAME_NAME = "LIGHTHOUSE KEEPERS"
Config.TAGLINE = "The light must never go out."
Config.VERSION = "v0.2 alpha"
Config.MAX_PLAYERS = 8
Config.DOCK_COUNT = 8
Config.INVITE_TTL = 60 -- seconds an invite stays valid
Config.FULL_LOBBY_COUNTDOWN = 5 -- when a lobby fills up, it sails after this many seconds
Config.COUNTDOWN = { Public = 20, Friends = 20, Invite = 60 }

Config.HOW_TO_PLAY = {
	{ "The Port", "Step on the white square at a dock to open a lobby, or to board an open one. The ship sails when the timer ends, or when the host sets sail." },
	{ "By Day", "Gather Wood, Scrap and Food. Repair the lighthouse and lay spike traps." },
	{ "By Night", "Things climb out of the sea. Hold the lighthouse with blade and trap. Dodge rolls cost stamina, so do not flail." },
	{ "The Light", "One of you must work the lamp. Ships pass in the dark. Keep the beam on them or they break on the rocks and you lose supplies." },
	{ "The Count", "A boss rises every 10 days. Survive 100 days, then reach the dock to escape on the rescue ship." },
	{ "Controls", "PC: F to attack, Shift to dodge. Mobile: use the on-screen buttons. Hold the prompt at the lamp to operate it, then aim." },
}

Config.UPDATES = {
	{ "v0.2 alpha", { "Port hub with 8 docks", "Public, friends-only and invite-only lobbies", "New drowned-lighthouse UI", "Invite settings" } },
	{ "v0.1 alpha", { "100-day survival loop", "Bosses every 10 days", "Ships that need your light", "Save system" } },
}

Config.CREDITS = { "Created by ZXT Killer", "Built with Roblox Studio", "Thank you for keeping the light." }

if RunService:IsServer() then
	local reserved = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0
	Config.Mode = Config.DEV_FORCE_MODE or (reserved and "Game" or "Hub")
	ReplicatedStorage:SetAttribute("Mode", Config.Mode)
else
	local mode = ReplicatedStorage:GetAttribute("Mode")
	while not mode do
		task.wait(0.1)
		mode = ReplicatedStorage:GetAttribute("Mode")
	end
	Config.Mode = mode
end

return Config
