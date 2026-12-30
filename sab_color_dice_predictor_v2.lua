--[[
    SAB COLOR DICE PREDICTOR PRO V2
    Delta Executor | Mobile
    Manual color tracking
    Statistical predictions only
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- Remove previous GUI
local old = player.PlayerGui:FindFirstChild("SABPredictor")
if old then
    old:Destroy()
end

local colors = {
    {name = "YELLOW", color = Color3.fromRGB(255, 210, 40)},
    {name = "RED", color = Color3.fromRGB(255, 65, 75)},
    {name = "BLUE", color = Color3.fromRGB(55, 130, 255)},
    {name = "PURPLE", color = Color3.fromRGB(175, 75, 255)},
    {name = "ORANGE", color = Color3.fromRGB(255, 135, 40)},
    {name = "GREEN", color = Color3.fromRGB(50, 220, 125)}
}

local history = {}
local maxHistory = 20

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "SABPredictor"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 320, 0, 460)
main.Position = UDim2.new(0.5, -160, 0.5, -230)
main.BackgroundColor3 = Color3.fromRGB(17, 16, 27)
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local outline = Instance.new("UIStroke", main)
outline.Color = Color3.fromRGB(160, 80, 255)
outline.Thickness = 2

local function label(parent, text, size, pos, color)
    local obj = Instance.new("TextLabel", parent)
    obj.Size = size
    obj.Position = pos
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.new(1, 1, 1)
    obj.TextSize = 13
    obj.Font = Enum.Font.GothamBold
    return obj
end

-- HEADER
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(37, 25, 55)
header.BorderSizePixel = 0
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)

label(header, "✦ COLOR DICE PRO", UDim2.new(1, -55, 1, 0), UDim2.new(0, 14, 0, 0), Color3.fromRGB(220, 180, 255))

local close = Instance.new("TextButton", header)
close.Size = UDim2.new(0, 35, 0, 35)
close.Position = UDim2.new(1, -43, 0, 10)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(180, 45, 65)
close.Font = Enum.Font.GothamBold
close.TextSize = 16
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- PREDICTION PANEL
local panel = Instance.new("Frame", main)
panel.Size = UDim2.new(1, -24, 0, 85)
panel.Position = UDim2.new(0, 12, 0, 65)
panel.BackgroundColor3 = Color3.fromRGB(35, 25, 50)
panel.BorderSizePixel = 0
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

label(panel, "NEXT COLOR PREDICTION", UDim2.new(1, 0, 0, 25), UDim2.new(0, 0, 0, 5), Color3.fromRGB(180, 150, 210))

local prediction = label(panel, "WAITING FOR ROLLS...", UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 32), Color3.new(1, 1, 1))
prediction.TextSize = 18

-- COLOR BUTTONS
label(main, "ADD DICE RESULT", UDim2.new(1, -24, 0, 25), UDim2.new(0, 12, 0, 160), Color3.fromRGB(210, 175, 255))

local buttons = Instance.new("Frame", main)
buttons.Size = UDim2.new(1, -24, 0, 100)
buttons.Position = UDim2.new(0, 12, 0, 190)
buttons.BackgroundTransparency = 1

local grid = Instance.new("UIGridLayout", buttons)
grid.CellSize = UDim2.new(0, 94, 0, 43)
grid.CellPadding = UDim2.new(0, 6, 0, 8)

-- STATISTICS
label(main, "COLOR STATISTICS", UDim2.new(1, -24, 0, 25), UDim2.new(0, 12, 0, 300), Color3.fromRGB(210, 175, 255))

local stats = label(main, "Total Rolls: 0", UDim2.new(1, -24, 0, 60), UDim2.new(0, 12, 0, 325), Color3.fromRGB(225, 220, 235))
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Top
stats.TextSize = 11

-- HISTORY
local historyText = label(main, "History: Empty", UDim2.new(1, -24, 0, 25), UDim2.new(0, 12, 0, 385), Color3.fromRGB(190, 180, 210))
historyText.TextXAlignment = Enum.TextXAlignment.Left
historyText.TextSize = 11

-- CLEAR BUTTON
local clear = Instance.new("TextButton", main)
clear.Size = UDim2.new(1, -24, 0, 30)
clear.Position = UDim2.new(0, 12, 0, 420)
clear.BackgroundColor3 = Color3.fromRGB(115, 55, 175)
clear.Text = "CLEAR HISTORY"
clear.TextColor3 = Color3.new(1, 1, 1)
clear.Font = Enum.Font.GothamBold
clear.TextSize = 12
Instance.new("UICorner", clear).CornerRadius = UDim.new(0, 8)

-- UPDATE
local function update()
    local counts = {0, 0, 0, 0, 0, 0}
    for _, v in ipairs(history) do
        counts[v] = counts[v] + 1
    end

    local lines = {"Total Rolls: " .. #history}
    for i, c in ipairs(colors) do
        local percent = 0
        if #history > 0 then
            percent = math.floor(counts[i] / #history * 100)
        end
        table.insert(lines, c.name .. ": " .. percent .. "%")
    end
    stats.Text = table.concat(lines, "\n")

    local recent = {}
    for i = math.max(1, #history - 7), #history do
        if history[i] then
            table.insert(recent, colors[history[i]].name)
        end
    end
    historyText.Text = "Recent: " .. (#recent > 0 and table.concat(recent, ", ") or "Empty")

    if #history == 0 then
        prediction.Text = "WAITING FOR ROLLS..."
        prediction.TextColor3 = Color3.new(1, 1, 1)
        return
    end

    local best = 1
    for i = 2, 6 do
        if counts[i] > counts[best] then
            best = i
        end
    end

    local tied = {}
    for i = 1, 6 do
        if counts[i] == counts[best] then
            table.insert(tied, i)
        end
    end

    best = tied[math.random(1, #tied)]
    prediction.Text = "NEXT: " .. colors[best].name
    prediction.TextColor3 = colors[best].color
end

-- CREATE COLOR BUTTONS
for i, c in ipairs(colors) do
    local btn = Instance.new("TextButton", buttons)
    btn.Text = c.name
    btn.TextColor3 = Color3.fromRGB(20, 20, 25)
    btn.BackgroundColor3 = c.color
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

    btn.MouseButton1Click:Connect(function()
        table.insert(history, i)
        if #history > maxHistory then
            table.remove(history, 1)
        end
        update()
    end)
end

clear.MouseButton1Click:Connect(function()
    table.clear(history)
    update()
end)

-- MOBILE DRAG
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

update()
print("COLOR DICE PRO LOADED!")
