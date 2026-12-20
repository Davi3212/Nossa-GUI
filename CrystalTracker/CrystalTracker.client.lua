-- Crystal Tracker - prototipo seguro para Roblox Studio
-- Coloque este LocalScript em StarterPlayer > StarterPlayerScripts.
-- Os controles abaixo simulam o progresso localmente; nao automatizam jogos de terceiros.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local LIMIT = 3000
local amount = 0
local leverUsed = false

local gui = Instance.new("ScreenGui")
gui.Name = "CrystalTracker"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(290, 225)
panel.Position = UDim2.new(0, 24, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(25, 29, 38)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(75, 174, 255)
stroke.Thickness = 1.5
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 34)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.Text = "CRYSTAL TRACKER"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = panel

local counter = Instance.new("TextLabel")
counter.Size = UDim2.new(1, -20, 0, 30)
counter.Position = UDim2.fromOffset(10, 48)
counter.BackgroundTransparency = 1
counter.TextColor3 = Color3.fromRGB(120, 205, 255)
counter.Font = Enum.Font.GothamBold
counter.TextSize = 20
counter.Parent = panel

local barBack = Instance.new("Frame")
barBack.Size = UDim2.new(1, -24, 0, 12)
barBack.Position = UDim2.fromOffset(12, 84)
barBack.BackgroundColor3 = Color3.fromRGB(54, 61, 75)
barBack.BorderSizePixel = 0
barBack.Parent = panel
Instance.new("UICorner", barBack).CornerRadius = UDim.new(1, 0)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0, 0, 1, 0)
bar.BackgroundColor3 = Color3.fromRGB(54, 190, 255)
bar.BorderSizePixel = 0
bar.Parent = barBack
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.fromOffset(10, 103)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(220, 225, 235)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = panel

local function makeButton(name, text, x, y, w, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(w, 34)
    button.Position = UDim2.fromOffset(x, y)
    button.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Text = text
    button.AutoButtonColor = true
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function refresh()
    counter.Text = string.format("%d / %d L", amount, LIMIT)
    bar:TweenSize(UDim2.new(amount / LIMIT, 0, 1, 0), "Out", "Quad", 0.15, true)

    if amount >= LIMIT then
        status.Text = leverUsed and "Teste concluido: alavanca acionada." or "Meta atingida! Alavanca liberada."
    else
        status.Text = "Junte cristais ate atingir 3.000 L."
    end
end

makeButton("AddTest", "+100 (teste)", 12, 139, 126, function()
    amount = math.min(LIMIT, amount + 100)
    refresh()
end)

makeButton("RemoveTest", "-100 (teste)", 152, 139, 126, function()
    amount = math.max(0, amount - 100)
    if amount < LIMIT then leverUsed = false end
    refresh()
end)

local leverButton = makeButton("LeverTest", "ACIONAR ALAVANCA", 12, 181, 166, function()
    if amount >= LIMIT then
        leverUsed = true
        refresh()
    else
        status.Text = "A alavanca ainda esta bloqueada."
    end
end)

makeButton("ResetTest", "ZERAR", 190, 181, 88, function()
    amount = 0
    leverUsed = false
    refresh()
end)

-- Arrastar a janela pela barra superior, mantendo-a dentro da tela.
local dragging = false
local dragStart
local startPos
local dragInput

local function clampPosition(x, y)
    local camera = workspace.CurrentCamera
    if not camera then return x, y end
    local viewport = camera.ViewportSize
    local panelSize = panel.AbsoluteSize
    local maxX = math.max(0, viewport.X - panelSize.X)
    local maxY = math.max(0, viewport.Y - panelSize.Y)
    return math.clamp(x, 0, maxX), math.clamp(y, 0, maxY)
end

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.AbsolutePosition
        if input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        local x, y = clampPosition(startPos.X + delta.X, startPos.Y + delta.Y)
        panel.Position = UDim2.fromOffset(x, y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        dragInput = nil
    end
end)

refresh()
