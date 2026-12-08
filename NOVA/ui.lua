-- NOVA/ui.lua — casca visual compacta + helpers de janela
local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local Workspace  = game:GetService("Workspace")

local N      = getgenv().NOVA
local Theme  = N.Theme
local State  = N.State
local Create = N.Create
local Round  = N.Round

local player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local gui = Instance.new("ScreenGui")
gui.Name           = "NOVA_Compact"
gui.ResetOnSpawn   = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success = false
if typeof(gethui) == "function" then
    success = pcall(function() gui.Parent = gethui() end)
end
if not success then success = pcall(function() gui.Parent = CoreGui end) end
if not success then gui.Parent = player:WaitForChild("PlayerGui") end

-- Dimensões compactas
local MAIN_W, MAIN_H = 290, 340
local HEADER_H       = 42
local SIDEBAR_W      = 68

-- MAIN
local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(MAIN_W, MAIN_H),
    Position = UDim2.new(0.5, -MAIN_W/2, 0.5, -MAIN_H/2),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Active = true,
}, gui)
Round(Main,11)
Create("UIStroke", { Color = Color3.fromRGB(92,68,145), Thickness = 1.2 }, Main)

-- HEADER
local Header = Create("Frame", {
    Size = UDim2.new(1,0,0,HEADER_H),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, Main)
Round(Header,10)

Create("TextLabel", {
    Size = UDim2.new(0,150,1,0),
    Position = UDim2.fromOffset(11,0),
    BackgroundTransparency = 1,
    Text = "NOVA / PANEL",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Minimize = Create("TextButton", {
    Size = UDim2.fromOffset(25,24),
    Position = UDim2.new(1,-59,0,9),
    Text = "—",
    TextColor3 = Theme.White,
    BackgroundColor3 = Theme.Button,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
}, Header)
Round(Minimize,6)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(25,24),
    Position = UDim2.new(1,-30,0,9),
    Text = "×",
    TextColor3 = Theme.White,
    BackgroundColor3 = Color3.fromRGB(135,48,68),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
}, Header)
Round(Close,6)

-- SIDEBAR
local Sidebar = Create("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, -(HEADER_H + 10)),
    Position = UDim2.fromOffset(7, HEADER_H + 5),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, Main)
Round(Sidebar,8)
Create("UIListLayout", {
    Padding = UDim.new(0,7),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)
Create("UIPadding", { PaddingTop = UDim.new(0,8) }, Sidebar)

-- CONTENT
local Content = Create("ScrollingFrame", {
    Size = UDim2.new(1, -(SIDEBAR_W + 20), 1, -(HEADER_H + 13)),
    Position = UDim2.fromOffset(SIDEBAR_W + 14, HEADER_H + 6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.Purple,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0,0,0,0),
}, Main)
Create("UIListLayout", { Padding = UDim.new(0,7), SortOrder = Enum.SortOrder.LayoutOrder }, Content)

-- FPS PANEL (persistente, fora do Main)
local fpsFrame = Create("Frame", {
    Size = UDim2.fromOffset(110,46),
    Position = UDim2.fromOffset(10,10),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Visible = State.fpsCounter,
    AnchorPoint = Vector2.new(0,0),
}, gui)
Round(fpsFrame,7)
Create("UIStroke", { Color = Theme.Purple, Thickness = 1 }, fpsFrame)

local fpsLabel = Create("TextLabel", {
    Size = UDim2.new(1,-8,0,22),
    Position = UDim2.fromOffset(4,3),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Theme.Purple,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
}, fpsFrame)

local ftLabel = Create("TextLabel", {
    Size = UDim2.new(1,-8,0,12),
    Position = UDim2.fromOffset(4,26),
    BackgroundTransparency = 1,
    Text = "16.7 ms",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = State.frameTime,
}, fpsFrame)

local perfBar = Create("Frame", {
    Size = UDim2.new(1,-8,0,3),
    Position = UDim2.new(0,4,1,-6),
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Visible = State.perfGraph,
}, fpsFrame)
Round(perfBar,2)

-- BUBBLE
local Bubble = Create("TextButton", {
    Size = UDim2.fromOffset(34,34),
    Position = UDim2.new(0.05,0,0.5,0),
    BackgroundColor3 = Theme.Purple,
    Text = "N",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    Visible = false,
}, gui)
Round(Bubble,100)

-- DRAG (mobile + mouse)
local dragging, dragInput, dragStart, startPosition = false, nil, nil, nil

N.track(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        if input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end
end))

N.track(UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end
end))

N.track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragInput = nil
    end
end))

-- HELPERS EXPOSTOS
function N.positionFps(pos)
    local m = 10
    if pos == "Top Left" then
        fpsFrame.AnchorPoint = Vector2.new(0,0)
        fpsFrame.Position = UDim2.fromOffset(m,m)
    elseif pos == "Top Right" then
        fpsFrame.AnchorPoint = Vector2.new(1,0)
        fpsFrame.Position = UDim2.new(1,-m,0,m)
    elseif pos == "Bottom Left" then
        fpsFrame.AnchorPoint = Vector2.new(0,1)
        fpsFrame.Position = UDim2.new(0,m,1,-m)
    elseif pos == "Bottom Right" then
        fpsFrame.AnchorPoint = Vector2.new(1,1)
        fpsFrame.Position = UDim2.new(1,-m,1,-m)
    end
end
N.positionFps(State.fpsPosition)

function N.applyCompact()
    if State.compact then
        Main.Size = UDim2.fromOffset(290, 340)
        Main.Position = UDim2.new(0.5, -145, 0.5, -170)
    else
        Main.Size = UDim2.fromOffset(330, 420)
        Main.Position = UDim2.new(0.5, -165, 0.5, -210)
    end
end

function N.applyFloating()
    if not State.floatingButton and Bubble.Visible then
        Bubble.Visible = false
        Main.Visible = true
    end
end

function N.applyTheme(name)
    local nt = N.ThemePresets[name]
    if not nt then return end
    local map = {}
    for k, v in pairs(Theme) do
        if nt[k] and nt[k] ~= v then map[v] = nt[k] end
    end
    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
            if map[obj.BackgroundColor3] then obj.BackgroundColor3 = map[obj.BackgroundColor3] end
        end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if map[obj.TextColor3] then obj.TextColor3 = map[obj.TextColor3] end
        end
        if obj:IsA("UIStroke") and map[obj.Color] then obj.Color = map[obj.Color] end
        if obj:IsA("ScrollingFrame") and map[obj.ScrollBarImageColor3] then
            obj.ScrollBarImageColor3 = map[obj.ScrollBarImageColor3]
        end
    end
    for k, v in pairs(nt) do Theme[k] = v end
end

-- BOTÕES
Minimize.Activated:Connect(function()
    if not State.floatingButton then return end
    Main.Visible = false
    Bubble.Visible = true
end)
Bubble.Activated:Connect(function()
    Main.Visible = true
    Bubble.Visible = false
end)
Close.Activated:Connect(function() gui:Destroy() end)

-- EXPÕE PARA OS OUTROS MÓDULOS
N.gui      = gui
N.Main     = Main
N.Header   = Header
N.Sidebar  = Sidebar
N.Content  = Content
N.Minimize = Minimize
N.Close    = Close
N.Bubble   = Bubble
N.fpsFrame = fpsFrame
N.fpsLabel = fpsLabel
N.ftLabel  = ftLabel
N.perfBar  = perfBar
