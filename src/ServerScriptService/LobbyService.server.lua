-- Hub: dock lobbies (public / friends only / invite only), invites, barriers, start and teleport.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Hub" then return end

local runStore = DataStoreService:GetDataStore("RunData_v1")
local Roster = require(ReplicatedStorage:WaitForChild("Roster"))

local promptRemote = ReplicatedStorage:WaitForChild("LobbyPrompt")
local createRemote = ReplicatedStorage:WaitForChild("LobbyCreate")
local leaveRemote = ReplicatedStorage:WaitForChild("LobbyLeave")
local startRemote = ReplicatedStorage:WaitForChild("LobbyStart")
local inviteRemote = ReplicatedStorage:WaitForChild("LobbyInvite")
local updateRemote = ReplicatedStorage:WaitForChild("LobbyUpdate")
local receivedRemote = ReplicatedStorage:WaitForChild("InviteReceived")
local responseRemote = ReplicatedStorage:WaitForChild("InviteResponse")
local messageRemote = ReplicatedStorage:WaitForChild("LobbyMessage")

local docksFolder = workspace:WaitForChild("Docks")
local docks = {}
for i = 1, Config.DOCK_COUNT do
	local model = docksFolder:WaitForChild("Dock" .. i)
	docks[i] = {
		pad = model:WaitForChild("Pad"),
		spawn = model:WaitForChild("LobbySpawn"),
		exit = model:WaitForChild("ExitSpawn"),
		label = model:WaitForChild("SignPost"):WaitForChild("SignGui"):WaitForChild("Label"),
	}
end

local lobbies = {} -- [dockId] = lobby
local lobbiesById = {} -- [lobbyId] = lobby
local playerLobby = {} -- [player] = lobby
local pendingDock = {} -- [player] = dockId (choosing options)
local pendingInfo = {} -- [player] = { savedDay = n or nil }
local dockChooser = {} -- [dockId] = player
local lastTouch = {}
local nextId = 1

local function now()
	return workspace:GetServerTimeNow()
end

local function toast(player, text)
	if player and player.Parent then
		messageRemote:FireClient(player, text)
	end
end

local function areFriends(a, b)
	if a == b then return true end
	local ok, result = pcall(function()
		return a:IsFriendsWith(b.UserId)
	end)
	return ok and result == true
end

local function modeLabel(mode)
	if mode == "Public" then return "Public" end
	if mode == "Friends" then return "Friends only" end
	return "Invite only"
end

local function setIdleSign(dockId)
	docks[dockId].label.Text = string.format("DOCK %d\nOPEN\nStep on the white square to host", dockId)
end

local function updateSign(lobby)
	local label = docks[lobby.dockId].label
	if lobby.started then
		label.Text = string.format("DOCK %d\nSetting sail...", lobby.dockId)
		return
	end
	local remaining = math.max(0, math.ceil(lobby.startAt - now()))
	label.Text = string.format("DOCK %d  -  %s's ship\n%s  %d/%d\nSails in %ds", lobby.dockId, lobby.owner.DisplayName, modeLabel(lobby.mode), lobby.count, lobby.max, remaining)
end

local function snapshot(lobby)
	local members = {}
	for p in pairs(lobby.members) do
		table.insert(members, { name = p.DisplayName, userId = p.UserId })
	end
	table.sort(members, function(a, b)
		return a.name < b.name
	end)
	return {
		dockId = lobby.dockId,
		ownerId = lobby.owner.UserId,
		ownerName = lobby.owner.DisplayName,
		mode = lobby.mode,
		max = lobby.max,
		count = lobby.count,
		startAt = lobby.startAt,
		continueRun = lobby.continueRun,
		difficulty = lobby.difficulty,
		members = members,
	}
end

local function broadcast(lobby)
	local info = snapshot(lobby)
	for p in pairs(lobby.members) do
		updateRemote:FireClient(p, info)
	end
end

local function teleportInside(player, lobby)
	local char = player.Character
	if char and char.PrimaryPart then
		local offset = Vector3.new(math.random(-4, 4), 3, math.random(-12, 12))
		char:PivotTo(CFrame.new(docks[lobby.dockId].spawn.Position + offset))
	end
end

local function ejectPlayer(player, dockId)
	local char = player.Character
	if char and char.PrimaryPart then
		local offset = Vector3.new(math.random(-3, 3), 3, 0)
		char:PivotTo(CFrame.new(docks[dockId].exit.Position + offset))
	end
end

local function addMember(lobby, player)
	lobby.members[player] = true
	lobby.count += 1
	playerLobby[player] = lobby
	player:SetAttribute("InLobby", true)
	teleportInside(player, lobby)
	if lobby.count >= lobby.max then
		lobby.startAt = math.min(lobby.startAt, now() + Config.FULL_LOBBY_COUNTDOWN)
	end
	broadcast(lobby)
	updateSign(lobby)
end

local function closeLobby(lobby, eject)
	if lobby.closed then return end
	lobby.closed = true
	lobbies[lobby.dockId] = nil
	lobbiesById[lobby.id] = nil
	for p in pairs(lobby.members) do
		playerLobby[p] = nil
		p:SetAttribute("InLobby", false)
		updateRemote:FireClient(p, nil)
		if eject then
			if p ~= lobby.owner then
				toast(p, "The host closed the lobby.")
			end
			ejectPlayer(p, lobby.dockId)
		end
	end
	lobby.members = {}
	lobby.count = 0
	setIdleSign(lobby.dockId)
end

local function removeMember(lobby, player, eject)
	if lobby.closed or not lobby.members[player] then return end
	if player == lobby.owner then
		closeLobby(lobby, true) -- the host leaving closes the lobby
		return
	end
	lobby.members[player] = nil
	lobby.count -= 1
	playerLobby[player] = nil
	player:SetAttribute("InLobby", false)
	updateRemote:FireClient(player, nil)
	if eject then
		ejectPlayer(player, lobby.dockId)
	end
	broadcast(lobby)
	updateSign(lobby)
end

local function startLobby(lobby)
	if lobby.started or lobby.closed then return end
	lobby.started = true

	local list = {}
	for p in pairs(lobby.members) do
		if p.Parent then
			table.insert(list, p)
		end
	end
	if #list == 0 then
		closeLobby(lobby, false)
		return
	end

	for _, p in ipairs(list) do
		toast(p, "Setting sail...")
	end
	updateSign(lobby)
	task.wait(2)

	local ok, err = pcall(function()
		local opts = Instance.new("TeleportOptions")
		opts.ShouldReserveServer = true
		opts:SetTeleportData({
			mode = lobby.mode,
			max = lobby.max,
			ownerId = lobby.owner.UserId,
			continueRun = lobby.continueRun,
		difficulty = lobby.difficulty,
		})
		TeleportService:TeleportAsync(game.PlaceId, list, opts)
	end)

	if ok then
		task.delay(8, function()
			closeLobby(lobby, false)
		end)
	else
		warn("Teleport failed: " .. tostring(err))
		for _, p in ipairs(list) do
			toast(p, "The ship could not sail (teleports only work in the published game). Trying again soon.")
		end
		lobby.started = false
		lobby.startAt = now() + 10
		broadcast(lobby)
	end
end

local function runLobby(lobby)
	while not lobby.closed do
		updateSign(lobby)
		if not lobby.started and now() >= lobby.startAt then
			startLobby(lobby)
		end
		task.wait(0.5)
	end
end

local function createLobby(owner, dockId, mode, maxPlayers, continueRun, difficulty)
	if lobbies[dockId] or playerLobby[owner] then return end
	local lobby = {
		id = nextId,
		dockId = dockId,
		owner = owner,
		mode = mode,
		max = maxPlayers,
		members = {},
		count = 0,
		invites = {},
		started = false,
		closed = false,
continueRun = continueRun,
		difficulty = difficulty,
		startAt = now() + Config.COUNTDOWN[mode],
	}
	nextId += 1
	lobbies[dockId] = lobby
	lobbiesById[lobby.id] = lobby
	addMember(lobby, owner)
	task.spawn(runLobby, lobby)
end

local function tryJoin(player, lobby)
	if lobby.closed or lobby.started then
		toast(player, "That ship is already sailing.")
		return
	end
	if lobby.count >= lobby.max then
		toast(player, "That lobby is full.")
		return
	end
	if lobby.mode == "Friends" and not areFriends(player, lobby.owner) then
		toast(player, "Friends only. Only the host's friends may board.")
		return
	end
	if lobby.mode == "Invite" then
		local expires = lobby.invites[player.UserId]
		if not expires or expires < now() then
			toast(player, "Invite only. Ask the host to invite you.")
			return
		end
	end
	-- state may have changed while we waited on the friends check
	if lobby.closed or lobby.started or lobby.count >= lobby.max or playerLobby[player] or not player.Parent then return end
	lobby.invites[player.UserId] = nil
	addMember(lobby, player)
end

local function clearPending(player)
	local dockId = pendingDock[player]
	if dockId and dockChooser[dockId] == player then
		dockChooser[dockId] = nil
	end
	pendingDock[player] = nil
	pendingInfo[player] = nil
end

local function onPadTouched(dockId, hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player then return end
	local t = os.clock()
	if (lastTouch[player] or 0) + 1 > t then return end
	lastTouch[player] = t

	if playerLobby[player] or pendingDock[player] then return end

	local lobby = lobbies[dockId]
	if lobby then
		tryJoin(player, lobby)
		return
	end

	if dockChooser[dockId] then
		toast(player, "Someone is preparing this dock.")
		return
	end

	pendingDock[player] = dockId
	dockChooser[dockId] = player
	task.delay(45, function()
		if pendingDock[player] == dockId then
			clearPending(player)
		end
	end)

	task.spawn(function()
		local savedDay = nil
		local ok, data = pcall(function()
			return runStore:GetAsync("run_owner_" .. player.UserId)
		end)
		if ok and type(data) == "table" and data.day then
			savedDay = data.day
		end
		if pendingDock[player] ~= dockId then return end
		pendingInfo[player] = { savedDay = savedDay }
		promptRemote:FireClient(player, dockId, savedDay)
	end)
end

for i, dock in ipairs(docks) do
	setIdleSign(i)
	dock.pad.Touched:Connect(function(hit)
		onPadTouched(i, hit)
	end)
end

-- remotes
createRemote.OnServerEvent:Connect(function(player, dockId, mode, maxPlayers, wantsContinue, difficulty)
	if type(dockId) ~= "number" or pendingDock[player] ~= dockId then return end
	if mode ~= "Public" and mode ~= "Friends" and mode ~= "Invite" then return end
	maxPlayers = math.clamp(math.floor(tonumber(maxPlayers) or 4), 1, Config.MAX_PLAYERS)
	local info = pendingInfo[player]
	local continueRun = wantsContinue == true and info ~= nil and info.savedDay ~= nil
	clearPending(player)
	if not Roster.DifficultyById[difficulty] then
		difficulty = "Normal"
	end
	createLobby(player, dockId, mode, maxPlayers, continueRun, difficulty)
end)

leaveRemote.OnServerEvent:Connect(function(player)
	if pendingDock[player] then
		clearPending(player)
		return
	end
	local lobby = playerLobby[player]
	if lobby then
		removeMember(lobby, player, true)
	end
end)

startRemote.OnServerEvent:Connect(function(player)
	local lobby = playerLobby[player]
	if lobby and lobby.owner == player and not lobby.started then
		task.spawn(startLobby, lobby)
	end
end)

inviteRemote.OnServerEvent:Connect(function(owner, targetUserId)
	local lobby = playerLobby[owner]
	if not lobby or lobby.owner ~= owner or lobby.mode ~= "Invite" or lobby.started then return end
	if type(targetUserId) ~= "number" then return end
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or target == owner then return end

	if playerLobby[target] then
		toast(owner, target.DisplayName .. " is already aboard another ship.")
		return
	end
	if lobby.count >= lobby.max then
		toast(owner, "Your lobby is full.")
		return
	end
	local pref = target:GetAttribute("InvitePref") or "Everyone"
	if pref == "NoOne" then
		toast(owner, target.DisplayName .. " is not accepting invites.")
		return
	end
	if pref == "Friends" and not areFriends(owner, target) then
		toast(owner, target.DisplayName .. " only accepts invites from friends.")
		return
	end
	if lobby.closed then return end

	local existing = lobby.invites[target.UserId]
	if existing and existing - Config.INVITE_TTL + 5 > now() then
		toast(owner, "You already invited " .. target.DisplayName .. ".")
		return
	end

	lobby.invites[target.UserId] = now() + Config.INVITE_TTL
	receivedRemote:FireClient(target, {
		lobbyId = lobby.id,
		dockId = lobby.dockId,
		ownerName = owner.DisplayName,
		ttl = Config.INVITE_TTL,
	})
	toast(owner, "Invited " .. target.DisplayName .. ".")
end)

responseRemote.OnServerEvent:Connect(function(player, lobbyId, accept)
	local lobby = lobbiesById[lobbyId]
	if not lobby or lobby.closed then
		toast(player, "That lobby no longer exists.")
		return
	end
	local expires = lobby.invites[player.UserId]
	if not expires or expires < now() then
		toast(player, "That invite has expired.")
		return
	end
	if accept == true then
		if playerLobby[player] then
			toast(player, "Leave your current lobby first.")
			return
		end
		clearPending(player)
		tryJoin(player, lobby)
	else
		lobby.invites[player.UserId] = nil
		toast(lobby.owner, player.DisplayName .. " declined your invite.")
	end
end)

-- player lifecycle
local function onPlayerAdded(player)
	player:SetAttribute("InLobby", false)
	player.CharacterAdded:Connect(function()
		local lobby = playerLobby[player]
		if lobby and not lobby.closed then
			task.wait(0.3)
			teleportInside(player, lobby)
		end
	end)
end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

Players.PlayerRemoving:Connect(function(player)
	local lobby = playerLobby[player]
	if lobby then
		removeMember(lobby, player, false)
	end
	clearPending(player)
	lastTouch[player] = nil
end)
