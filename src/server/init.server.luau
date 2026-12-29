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
-- Build the map in a protected call. If a builder step fails, print the full
-- error and stack at the end of the Output so the cause is visible in one place.
local built, buildError = xpcall(MapBuilder.build, function(message)
	return debug.traceback(tostring(message), 2)
end)
if not built then
	warn(string.format("[%s] MAP BUILD FAILED:\n%s", Config.GameName, tostring(buildError)))
end

local GameManager = require(script:WaitForChild("GameManager"))
GameManager.start()

print(string.format("[%s] Server initialized (v%s)", Config.GameName, Config.Version))
