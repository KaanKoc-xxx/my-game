--[[
	GameManager (server only)
	Owns the NIGHT SHIFT game state and moves it through the phases:
	Waiting -> Shift -> Ended -> Waiting ...

	The server is the only place where the state changes.
	Clients only receive snapshots and show them.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)

local Phases = Config.Phases

local GameManager = {}

local state = {
	phase = Phases.Waiting,
	timeLeft = Config.Lobby.CountdownSeconds,
	shiftNumber = 0,
}

-- Players that finished loading and fired ClientReady.
local readyPlayers: { [Player]: boolean } = {}

local function countReady(): number
	local count = 0
	for _ in pairs(readyPlayers) do
		count += 1
	end
	return count
end

-- A plain copy of the state. Never send the live table to clients.
local function snapshot()
	return {
		phase = state.phase,
		timeLeft = state.timeLeft,
		shiftNumber = state.shiftNumber,
		readyPlayers = countReady(),
		minPlayers = Config.Lobby.MinPlayers,
	}
end

local function broadcast()
	Remotes.get("GameStateChanged"):FireAllClients(snapshot())
end

local function setPhase(phase: string, timeLeft: number)
	state.phase = phase
	state.timeLeft = timeLeft
	broadcast()
end

local function tickWaiting()
	if countReady() < Config.Lobby.MinPlayers then
		state.timeLeft = Config.Lobby.CountdownSeconds
		broadcast()
		return
	end

	state.timeLeft -= 1
	if state.timeLeft <= 0 then
		state.shiftNumber += 1
		setPhase(Phases.Shift, Config.Shift.DurationSeconds)
		return
	end
	broadcast()
end

local function tickShift()
	state.timeLeft -= 1
	if state.timeLeft <= 0 then
		setPhase(Phases.Ended, Config.Ended.DurationSeconds)
		return
	end
	broadcast()
end

local function tickEnded()
	state.timeLeft -= 1
	if state.timeLeft <= 0 then
		setPhase(Phases.Waiting, Config.Lobby.CountdownSeconds)
		return
	end
	broadcast()
end

local function onTick()
	-- Not enough ready players: stop the action and go back to the lobby.
	if countReady() < Config.Lobby.MinPlayers then
		if state.phase ~= Phases.Waiting or state.timeLeft ~= Config.Lobby.CountdownSeconds then
			setPhase(Phases.Waiting, Config.Lobby.CountdownSeconds)
		end
		return
	end

	if state.phase == Phases.Waiting then
		tickWaiting()
	elseif state.phase == Phases.Shift then
		tickShift()
	elseif state.phase == Phases.Ended then
		tickEnded()
	end
end

local function onClientReady(player: Player)
	-- The event takes no arguments. Ignore anything the client sends.
	if not player:IsDescendantOf(Players) then
		return
	end
	if readyPlayers[player] then
		return
	end

	readyPlayers[player] = true
	broadcast()
end

local function onPlayerRemoving(player: Player)
	readyPlayers[player] = nil
	broadcast()
end

local function onGetGameState(_player: Player)
	-- Read-only query. No arguments are used, so there is nothing to trust from the client.
	return snapshot()
end

-- Starts the game loop. Call once from the server entry script.
function GameManager.start()
	Remotes.get("ClientReady").OnServerEvent:Connect(onClientReady)
	Remotes.get("GetGameState").OnServerInvoke = onGetGameState
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	broadcast()

	task.spawn(function()
		while true do
			task.wait(1)
			onTick()
		end
	end)
end

return GameManager
