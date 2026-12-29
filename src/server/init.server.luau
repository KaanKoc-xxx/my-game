--[[
	Server entry point (ServerScriptService.Server)
	Creates the remotes, builds the map, then starts the game systems.
	Keep this file small. Put game logic in modules next to it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)

Remotes.serverInit()

local MapBuilder = require(script:WaitForChild("MapBuilder"))
MapBuilder.build()

local GameManager = require(script:WaitForChild("GameManager"))
GameManager.start()

print(string.format("[%s] Server initialized (v%s)", Config.GameName, Config.Version))
