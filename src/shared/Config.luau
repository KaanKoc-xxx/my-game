--[[
	Config
	Single source of truth for NIGHT SHIFT settings.
	Shared by the server and the client. Change values here, not in other scripts.
]]

local Config = {}

Config.GameName = "NIGHT SHIFT"
Config.Version = "0.1.0"

-- Name of the folder the server creates in ReplicatedStorage for all remotes.
Config.RemoteFolderName = "NightShiftRemotes"

-- Game phases. The server moves the game through these in order.
Config.Phases = {
	Waiting = "Waiting", -- Lobby countdown before a shift starts
	Shift = "Shift", -- A night shift is running
	Ended = "Ended", -- Short break after a shift ends
}

Config.Lobby = {
	MinPlayers = 1, -- Players that must be ready before the countdown runs
	CountdownSeconds = 8,
}

Config.Shift = {
	DurationSeconds = 180, -- Length of one night shift
}

Config.Ended = {
	DurationSeconds = 8, -- Pause before the next lobby countdown
}

-- Ordinary supermarket tasks. Task logic comes in a later step.
Config.Tasks = {
	{ id = "restock", name = "Restock the shelves" },
	{ id = "mop", name = "Mop the entrance" },
	{ id = "freezer", name = "Check the freezers" },
	{ id = "bins", name = "Take out the trash" },
	{ id = "tills", name = "Count the tills" },
}

-- Strange events. Anomaly logic comes in a later step.
Config.Anomalies = {
	"Flickering lights",
	"Distant footsteps",
	"A shelf moves",
	"A voice on the intercom",
	"A door opens by itself",
}

return Config
