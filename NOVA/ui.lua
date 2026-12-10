-- NOVA/ui.lua — mobile-first interface shell
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local N = getgenv().NOVA
local Theme = N.Theme
local State = N.State
local Create = N.Create
local Round = N.Round
local player = Players.LocalPlayer

local function viewport()
    local camera = Workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(400, 700)
end

local gui = Instance.new("ScreenGui")
gui.Name = "NOVA_Mobile_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local attached = false
if typeof(gethui) == "function" then
    attached = pcall(function() gui.Parent = gethui() end)
end
if not attached then attached = pcall(function() gui.Parent = CoreGui end) end
if not attached then gui.Parent = player:WaitForChild("PlayerGui") end

local view = viewport()
local initialWidth = math.max(300, math.min(380, view.X - 20))
local initialHeight = math.max(340, math.min(440, view.Y - 28))

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(initialWidth, initialHeight),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true,
}, gui)
Round(Main, 12)

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Active = true,
}, Main)

local title = Create("TextLabel", {
    Size = UDim2.new(1, -112, 0, 20),
    Position = UDim2.fromOffset(14, 8),
    BackgroundTransparency = 1,
    Text = "NOVA",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

Create("TextLabel", {
    Size = UDim2.new(1, -112, 0, 14),
    Position = UDim2.fromOffset(14, 28),
    BackgroundTransparency = 1,
    Text = "MOBILE PANEL",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Minimize = Create("TextButton", {
    Size = UDim2.fromOffset(38, 36),
    Position = UDim2.new(1, -86, 0, 9),
    BackgroundColor3 = Theme.Button,
    Text = "—",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    AutoButtonColor = true,
}, Header)
Round(Minimize, 7)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(38, 36),
    Position = UDim2.new(1, -44, 0, 9),
    BackgroundColor3 = Theme.Button,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 20,
    AutoButtonColor = true,
}, Header)
Round(Close, 7)

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 76, 1, -66),
    Position = UDim2.fromOffset(8, 60),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Main)
Round(Sidebar, 9)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 7),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)

local Content = Create("ScrollingFrame", {
    Name = "Content",
    Size = UDim2.new(1, -98, 1, -68),
    Position = UDim2.fromOffset(92, 60),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ClipsDescendants = true,
}, Main)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 1),
    PaddingRight = UDim.new(0, 5),
}, Content)

Create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

local fpsFrame = Create("Frame", {
    Name = "FPSMonitor",
    Size = UDim2.fromOffset(112, 48),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Visible = State.fpsCounter,
}, gui)
Round(fpsFrame, 8)

local fpsLabel = Create("TextLabel", {
    Size = UDim2.new(1, -12, 0, 22),
    Position = UDim2.fromOffset(7, 4),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Theme.Purple,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
}, fpsFrame)

local ftLabel = Create("TextLabel", {
    Size = UDim2.new(1, -12, 0, 13),
    Position = UDim2.fromOffset(7, 26),
    BackgroundTransparency = 1,
    Text = "16.7 ms",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = State.frameTime,
}, fpsFrame)

local perfBar = Create("Frame", {
    Size = UDim2.new(1, -14, 0, 3),
    Position = UDim2.new(0, 7, 1, -6),
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Visible = State.perfGraph,
}, fpsFrame)
Round(perfBar, 2)

local Bubble = Create("TextButton", {
    Name = "NOVA_Bubble",
    Size = UDim2.fromOffset(46, 46),
    Position = UDim2.new(0.05, 0, 0.5, 0),
    BackgroundColor3 = Theme.Purple,
    Text = "N",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Visible = false,
    Active = true,
}, gui)
Round(Bubble, 23)

local function setWindowSize()
    local vp = viewport()
    local width = math.max(300, math.min(State.compact and 330 or 380, vp.X - 20))
    local height = math.max(320, math.min(State.compact and 380 or 440, vp.Y - 28))
    Main.Size = UDim2.fromOffset(width, height)
    Sidebar.Size = UDim2.new(0, 76, 1, -66)
    Content.Size = UDim2.new(1, -98, 1, -68)
end

function N.positionFps(pos)
    local margin = 10
    if pos == "Top Left" then
        fpsFrame.AnchorPoint = Vector2.new(0, 0)
        fpsFrame.Position = UDim2.fromOffset(margin, margin)
    elseif pos == "Top Right" then
        fpsFrame.AnchorPoint = Vector2.new(1, 0)
        fpsFrame.Position = UDim2.new(1, -margin, 0, margin)
    elseif pos == "Bottom Left" then
        fpsFrame.AnchorPoint = Vector2.new(0, 1)
        fpsFrame.Position = UDim2.new(0, margin, 1, -margin)
    elseif pos == "Bottom Right" then
        fpsFrame.AnchorPoint = Vector2.new(1, 1)
        fpsFrame.Position = UDim2.new(1, -margin, 1, -margin)
    end
end
N.positionFps(State.fpsPosition)

function N.applyCompact()
    setWindowSize()
end

function N.applyFloating()
    if not State.floatingButton and Bubble.Visible then
        Bubble.Visible = false
        Main.Visible = true
    end
    Minimize.Visible = State.floatingButton
end

function N.applyTheme(name)
    local preset = N.ThemePresets[name]
    if not preset then return end

    local old = {}
    for key, value in pairs(Theme) do old[key] = value end

    local replacements = {}
    for key, newValue in pairs(preset) do
        if old[key] then replacements[old[key]] = newValue end
        Theme[key] = newValue
    end

    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("GuiObject") then
            local replacement = replacements[object.BackgroundColor3]
            if replacement then object.BackgroundColor3 = replacement end
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") then
            local replacement = replacements[object.TextColor3]
            if replacement then object.TextColor3 = replacement end
        end
        if object:IsA("ScrollingFrame") then
            object.ScrollBarImageColor3 = Theme.Purple
        end
    end
    State.theme = name
end

local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

N.track(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        if input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end
end))

N.track(UIS.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end))

N.track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragInput = nil
    end
end))

local bubbleDragging = false
local bubbleStart, bubblePosition
N.track(Bubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragging = true
        bubbleStart = input.Position
        bubblePosition = Bubble.Position
    end
end))
N.track(UIS.InputChanged:Connect(function(input)
    if bubbleDragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - bubbleStart
        Bubble.Position = UDim2.new(
            bubblePosition.X.Scale, bubblePosition.X.Offset + delta.X,
            bubblePosition.Y.Scale, bubblePosition.Y.Offset + delta.Y
        )
    end
end))
N.track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragging = false
    end
end))

Minimize.Activated:Connect(function()
    if State.floatingButton then
        Main.Visible = false
        Bubble.Visible = true
    end
end)
Bubble.Activated:Connect(function()
    if not bubbleDragging then
        Main.Visible = true
        Bubble.Visible = false
    end
end)
Close.Activated:Connect(function()
    if N.unload then N.unload() else gui:Destroy() end
end)

N.track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(setWindowSize))
if Workspace.CurrentCamera then
    N.track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(setWindowSize))
end

setWindowSize()
N.applyFloating()

N.gui = gui
N.Main = Main
N.Header = Header
N.Sidebar = Sidebar
N.Content = Content
N.fpsFrame = fpsFrame
N.fpsLabel = fpsLabel
N.ftLabel = ftLabel
N.perfBar = perfBar
N.Bubble = Bubble
N.Minimize = Minimize
N.Close = Close
