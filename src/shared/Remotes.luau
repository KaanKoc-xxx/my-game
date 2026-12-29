--[[
	Remotes
	Creates and hands out the RemoteEvents and RemoteFunctions for NIGHT SHIFT.

	Server: call Remotes.serverInit() once at boot.
	Client: call Remotes.clientInit() once at boot.
	Both:   use Remotes.get("Name") to get a remote.

	The server owns the remote folder. Clients never create remotes.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)

local Remotes = {}

-- Server -> client: full game state snapshot (phase, timeLeft, shiftNumber, ...)
-- Client -> server: the local player is loaded and ready (no arguments used)
local EVENT_NAMES = {
	"GameStateChanged",
	"ClientReady",
}

-- Client -> server: returns the current game state snapshot (no arguments used)
local FUNCTION_NAMES = {
	"GetGameState",
}

local folder: Instance? = nil

local function getFolder(): Instance
	if folder and folder.Parent then
		return folder :: Instance
	end

	if RunService:IsServer() then
		error("Call Remotes.serverInit() before Remotes.get()", 2)
	end

	local existing = ReplicatedStorage:WaitForChild(Config.RemoteFolderName, 30) :: Instance?
	if not existing then
		error("Remote folder did not arrive from the server", 2)
	end
	folder = existing
	return existing :: Instance
end

local function createRemote(className: string, name: string, parent: Instance): Instance
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = parent
	return remote
end

-- Server only. Safe to call once at boot.
function Remotes.serverInit()
	if not RunService:IsServer() then
		error("Remotes.serverInit() can only run on the server", 2)
	end

	-- Remove an old folder (for example after a script reload in Studio).
	local old = ReplicatedStorage:FindFirstChild(Config.RemoteFolderName)
	if old then
		old:Destroy()
	end

	local newFolder = Instance.new("Folder")
	newFolder.Name = Config.RemoteFolderName

	for _, name in ipairs(EVENT_NAMES) do
		createRemote("RemoteEvent", name, newFolder)
	end
	for _, name in ipairs(FUNCTION_NAMES) do
		createRemote("RemoteFunction", name, newFolder)
	end

	newFolder.Parent = ReplicatedStorage
	folder = newFolder
	return Remotes
end

-- Client only. Waits until the server's remote folder exists.
function Remotes.clientInit()
	getFolder()
	return Remotes
end

-- Returns the remote with this name. Errors if the name is not in the lists above.
function Remotes.get(name: string): Instance
	local remote = getFolder():FindFirstChild(name)
	if not remote then
		error("Unknown remote: " .. tostring(name), 2)
	end
	return remote
end

return Remotes
