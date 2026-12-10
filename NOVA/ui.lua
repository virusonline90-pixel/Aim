-- NOVA/ui.lua — casca visual + helpers de janela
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

local function viewportX()
    local cam = Workspace.CurrentCamera
    return cam and cam.ViewportSize.X or 400
end

local gui = Instance.new("ScreenGui")
gui.Name             = "NOVA_Mobile_UI"
gui.ResetOnSpawn     = false
gui.IgnoreGuiInset   = true
gui.ZIndexBehavior   = Enum.ZIndexBehavior.Sibling

local success = false
if typeof(gethui) == "function" then
    success = pcall(function() gui.Parent = gethui() end)
end
if not success then
    success = pcall(function() gui.Parent = CoreGui end)
end
if not success then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 360, 0, 420),
    Position = UDim2.new(0.5,0,0.5,-210),
    AnchorPoint = Vector2.new(0.5,0),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Active = true
}, gui)

Main.Size = UDim2.new(
    0,
    math.min(360, viewportX() - 25),
    0, 420
)

Round(Main,13)

local stroke = Create("UIStroke", {
    Color = Color3.fromRGB(92,68,145),
    Thickness = 1.4
}, Main)

local Header = Create("Frame", {
    Size = UDim2.new(1,0,0,50),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)
Round(Header,12)

Create("TextLabel", {
    Size = UDim2.new(0,180,1,0),
    Position = UDim2.fromOffset(13,0),
    BackgroundTransparency = 1,
    Text = "NOVA  /  PANEL",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = Create("TextButton", {
    Size = UDim2.fromOffset(32,30),
    Position = UDim2.new(1,-74,0,10),
    Text = "—",
    TextColor3 = Theme.White,
    BackgroundColor3 = Theme.Button,
    Font = Enum.Font.GothamBold,
    TextSize = 16
}, Header)
Round(Minimize,7)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(32,30),
    Position = UDim2.new(1,-37,0,10),
    Text = "×",
    TextColor3 = Theme.White,
    BackgroundColor3 = Color3.fromRGB(135,48,68),
    Font = Enum.Font.GothamBold,
    TextSize = 20
}, Header)
Round(Close,7)

local Sidebar = Create("Frame", {
    Size = UDim2.new(0,82,1,-62),
    Position = UDim2.fromOffset(8,56),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)
Round(Sidebar,9)

Create("UIListLayout", {
    Padding = UDim.new(0,8),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

Create("UIPadding", {
    PaddingTop = UDim.new(0,10)
}, Sidebar)

local Content = Create("ScrollingFrame", {
    Size = UDim2.new(1,-106,1,-66),
    Position = UDim2.fromOffset(98,58),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.new(0,0,0,0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Main)

Create("UIListLayout", {
    Padding = UDim.new(0,9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

local fpsFrame = Create("Frame", {
    Size = UDim2.fromOffset(120, 54),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Visible = State.fpsCounter,
    AnchorPoint = Vector2.new(0,0)
}, gui)
Round(fpsFrame, 8)
Create("UIStroke", { Color = Theme.Purple, Thickness = 1 }, fpsFrame)

local fpsLabel = Create("TextLabel", {
    Size = UDim2.new(1, -8, 0, 24),
    Position = UDim2.fromOffset(4, 4),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Theme.Purple,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, fpsFrame)

local ftLabel = Create("TextLabel", {
    Size = UDim2.new(1, -8, 0, 14),
    Position = UDim2.fromOffset(4, 28),
    BackgroundTransparency = 1,
    Text = "16.7 ms",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = State.frameTime
}, fpsFrame)

local perfBar = Create("Frame", {
    Size = UDim2.new(1, -8, 0, 4),
    Position = UDim2.new(0, 4, 1, -8),
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Visible = State.perfGraph
}, fpsFrame)
Round(perfBar, 2)

local Bubble = Create("TextButton", {
    Size = UDim2.fromOffset(53,53),
    Position = UDim2.new(0.05,0,0.5,0),
    BackgroundColor3 = Theme.Purple,
    Text = "N",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    Visible = false
}, gui)
Round(Bubble,100)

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
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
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

function N.positionFps(pos)
    local margin = 10
    if pos == "Top Left" then
        fpsFrame.AnchorPoint = Vector2.new(0,0)
        fpsFrame.Position    = UDim2.fromOffset(margin, margin)
    elseif pos == "Top Right" then
        fpsFrame.AnchorPoint = Vector2.new(1,0)
        fpsFrame.Position    = UDim2.new(1,-margin,0,margin)
    elseif pos == "Bottom Left" then
        fpsFrame.AnchorPoint = Vector2.new(0,1)
        fpsFrame.Position    = UDim2.new(0,margin,1,-margin)
    elseif pos == "Bottom Right" then
        fpsFrame.AnchorPoint = Vector2.new(1,1)
        fpsFrame.Position    = UDim2.new(1,-margin,1,-margin)
    end
end
N.positionFps(State.fpsPosition)

function N.applyCompact()
    Main.Size = UDim2.new(
        0,
        math.min(State.compact and 300 or 360, viewportX() - 25),
        0,
        State.compact and 320 or 420
    )
    Main.Position = UDim2.new(0.5, 0, 0.5, -(State.compact and 160 or 210))
end

function N.applyFloating()
    if not State.floatingButton and Bubble.Visible then
        Bubble.Visible = false
        Main.Visible   = true
    end
end

function N.applyTheme(name)
    local newTheme = N.ThemePresets[name]
    if not newTheme then return end

    local map = {}
    for k, v in pairs(Theme) do
        if newTheme[k] and newTheme[k] ~= v then
            map[v] = newTheme[k]
        end
    end

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
            if map[obj.BackgroundColor3] then obj.BackgroundColor3 = map[obj.BackgroundColor3] end
        end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if map[obj.TextColor3] then obj.TextColor3 = map[obj.TextColor3] end
        end
        if obj:IsA("UIStroke") and map[obj.Color] then
            obj.Color = map[obj.Color]
        end
        if obj:IsA("ScrollingFrame") and map[obj.ScrollBarImageColor3] then
            obj.ScrollBarImageColor3 = map[obj.ScrollBarImageColor3]
        end
    end

    for k, v in pairs(newTheme) do Theme[k] = v end
    if stroke then stroke.Color = Theme.Purple end
end

Minimize.Activated:Connect(function()
    if not State.floatingButton then return end
    Main.Visible   = false
    Bubble.Visible = true
end)

Bubble.Activated:Connect(function()
    Main.Visible   = true
    Bubble.Visible = false
end)

Close.Activated:Connect(function()
    if N.unload then
        N.unload()
    else
        gui:Destroy()
    end
end)

N.gui        = gui
N.Main       = Main
N.Header     = Header
N.Sidebar    = Sidebar
N.Content    = Content
N.Minimize   = Minimize
N.Close      = Close
N.Bubble     = Bubble
N.fpsFrame   = fpsFrame
N.fpsLabel   = fpsLabel
N.ftLabel    = ftLabel
N.perfBar    = perfBar