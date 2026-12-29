--[[
	StatusGui (client only)
	Builds a small status panel with code: game title, phase, and timer.
	No Studio UI objects are needed.
]]

local Players = game:GetService("Players")

local StatusGui = {}

local GUI_NAME = "NightShiftStatusGui"

local PHASE_TEXT = {
	Waiting = "PREPARING SHIFT",
	Shift = "SHIFT IN PROGRESS",
	Ended = "SHIFT OVER",
}

local phaseLabel: TextLabel? = nil
local timerLabel: TextLabel? = nil

local function formatTime(seconds: number?): string
	local total = math.max(0, math.floor(seconds or 0))
	return string.format("%02d:%02d", total // 60, total % 60)
end

local function makeLabel(parent: Instance, name: string, y: number, height: number, textSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 12, 0, y)
	label.Size = UDim2.new(1, -24, 0, height)
	label.Font = Enum.Font.SourceSansBold
	label.TextSize = textSize
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Color3.fromRGB(235, 235, 230)
	label.Text = ""
	label.Parent = parent
	return label
end

-- Creates the ScreenGui. Safe to call again (it replaces the old GUI).
function StatusGui.init()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local old = playerGui:FindFirstChild(GUI_NAME)
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -20, 0, 20)
	panel.Size = UDim2.new(0, 250, 0, 100)
	panel.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
	panel.BackgroundTransparency = 0.15
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local title = makeLabel(panel, "Title", 8, 22, 20)
	title.Text = "NIGHT SHIFT"

	phaseLabel = makeLabel(panel, "Phase", 34, 20, 15)
	phaseLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	phaseLabel.Text = "CONNECTING..."

	timerLabel = makeLabel(panel, "Timer", 58, 30, 26)
	timerLabel.Text = "--:--"

	gui.Parent = playerGui
end

-- Shows a state snapshot that came from the server.
function StatusGui.update(state)
	if not phaseLabel or not timerLabel then
		return
	end

	local text = PHASE_TEXT[state.phase] or tostring(state.phase)
	if state.phase == "Shift" and (state.shiftNumber or 0) > 0 then
		text = string.format("%s  #%d", text, state.shiftNumber)
	end

	phaseLabel.Text = text
	timerLabel.Text = formatTime(state.timeLeft)
end

return StatusGui
