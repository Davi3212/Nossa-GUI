-- Menu GUI vazio e FIXO
-- Sem arraste, botoes ou animacoes.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local previous = playerGui:FindFirstChild("EmptyDraggableMenu")
if previous then
    previous:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "EmptyDraggableMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "FixedWindow"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Size = UDim2.fromOffset(260, 150)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(27, 30, 39)
panel.BorderSizePixel = 0
panel.Active = false
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(75, 150, 220)
outline.Thickness = 1.5
outline.Parent = panel

local top = Instance.new("TextLabel")
top.Name = "Title"
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(39, 45, 58)
top.BorderSizePixel = 0
top.Text = "MEU MENU"
top.TextColor3 = Color3.fromRGB(255, 255, 255)
top.Font = Enum.Font.GothamBold
top.TextSize = 14
top.Parent = panel

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = top
