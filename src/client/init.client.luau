--[[
	Client entry point (StarterPlayer.StarterPlayerScripts.Client)
	Waits for the server's remotes, builds the status panel, tells the server
	this player is ready, and shows the game state from the server.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)

Remotes.clientInit()

local StatusGui = require(script:WaitForChild("StatusGui"))
StatusGui.init()

-- Cosmetic flicker for the supermarket lights. Runs on this client only.
local LightFlicker = require(script:WaitForChild("LightFlicker"))
LightFlicker.start()

local GameStateChanged = Remotes.get("GameStateChanged")
local GetGameState = Remotes.get("GetGameState")
local ClientReady = Remotes.get("ClientReady")

local function applyState(state: any)
	-- The client does not trust the payload shape. Ignore it if it is wrong.
	if typeof(state) ~= "table" then
		return
	end
	StatusGui.update(state)
end

GameStateChanged.OnClientEvent:Connect(applyState)

-- Ask for the current state in case a broadcast was sent before we connected.
local ok, state = pcall(function()
	return GetGameState:InvokeServer()
end)
if ok then
	applyState(state)
end

ClientReady:FireServer()

print(string.format("[%s] Client ready (v%s)", Config.GameName, Config.Version))
