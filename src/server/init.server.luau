--[[
	Server entry point (ServerScriptService.Server)
	Creates the remotes, then starts the game systems.
	Keep this file small. Put game logic in modules next to it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)

Remotes.serverInit()

local GameManager = require(script:WaitForChild("GameManager"))
GameManager.start()

print(string.format("[%s] Server initialized (v%s)", Config.GameName, Config.Version))
