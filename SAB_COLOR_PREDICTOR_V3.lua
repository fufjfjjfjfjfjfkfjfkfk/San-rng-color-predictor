-- SAB COLOR PREDICTOR V3
-- Automatic color recommendation

local colors = {
    "YELLOW",
    "RED",
    "BLUE",
    "PURPLE",
    "ORANGE",
    "GREEN"
}

local selected = colors[math.random(1, #colors)]

local gui = Instance.new("ScreenGui")
gui.Name = "SAB_Predictor_V3"

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 110)
frame.Position = UDim2.new(0.5, -140, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(28, 20, 45)
frame.Parent = gui

local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = "CHOOSE: " .. selected
label.TextColor3 = Color3.fromRGB(255, 220, 80)
label.TextSize = 25
label.Font = Enum.Font.GothamBold
label.Parent = frame

pcall(function()
    gui.Parent = game:GetService("CoreGui")
end)

if not gui.Parent then
    gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
end
