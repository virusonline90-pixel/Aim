-- NOVA/ui.lua — full mobile panel
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local N = getgenv().NOVA
local Theme = N.Theme
local State = N.State
local Create, Round = N.Create, N.Round
local player = Players.LocalPlayer

local function getViewport()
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

local vp = getViewport()
local panelWidth = math.max(300, math.min(620, vp.X - 24))
local panelHeight = math.max(360, math.min(600, vp.Y - 36))

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(panelWidth, panelHeight),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true,
}, gui)
Round(Main, 16)

local mainStroke = Create("UIStroke", {
    Color = Theme.Purple,
    Thickness = 1,
    Transparency = 0.45,
}, Main)

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, Main)

local title = Create("TextLabel", {
    Size = UDim2.new(1, -150, 0, 30),
    Position = UDim2.fromOffset(20, 9),
    BackgroundTransparency = 1,
    Text = "NOVA",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

Create("TextLabel", {
    Size = UDim2.new(1, -150, 0, 17),
    Position = UDim2.fromOffset(21, 37),
    BackgroundTransparency = 1,
    Text = "MOBILE PANEL",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Minimize = Create("TextButton", {
    Name = "Minimize",
    Size = UDim2.fromOffset(42, 40),
    Position = UDim2.new(1, -98, 0, 13),
    BackgroundColor3 = Theme.Button,
    Text = "—",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    AutoButtonColor = true,
    ZIndex = 3,
}, Header)
Round(Minimize, 9)

local Close = Create("TextButton", {
    Name = "Close",
    Size = UDim2.fromOffset(42, 40),
    Position = UDim2.new(1, -49, 0, 13),
    BackgroundColor3 = Theme.Button,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 23,
    AutoButtonColor = true,
    ZIndex = 3,
}, Header)
Round(Close, 9)

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 100, 1, -82),
    Position = UDim2.fromOffset(10, 74),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Main)
Round(Sidebar, 11)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)

local Content = Create("ScrollingFrame", {
    Name = "Content",
    Size = UDim2.new(1, -128, 1, -84),
    Position = UDim2.fromOffset(120, 76),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ClipsDescendants = true,
}, Main)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 7),
}, Content)

Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

local fpsFrame = Create("Frame", {
    Name = "FPSMonitor",
    Size = UDim2.fromOffset(128, 58),
    Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Visible = State.fpsCounter,
}, gui)
Round(fpsFrame, 9)
Create("UIStroke", {
    Color = Theme.Purple,
    Thickness = 1,
    Transparency = 0.45,
}, fpsFrame)

local fpsLabel = Create("TextLabel", {
    Size = UDim2.new(1, -14, 0, 25),
    Position = UDim2.fromOffset(8, 5),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Theme.Purple,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
}, fpsFrame)

local ftLabel = Create("TextLabel", {
    Size = UDim2.new(1, -14, 0, 14),
    Position = UDim2.fromOffset(8, 31),
    BackgroundTransparency = 1,
    Text = "16.7 ms",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = State.frameTime,
}, fpsFrame)

local perfBar = Create("Frame", {
    Size = UDim2.new(1, -16, 0, 3),
    Position = UDim2.new(0, 8, 1, -6),
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0,
    Visible = State.perfGraph,
}, fpsFrame)
Round(perfBar, 2)

local Bubble = Create("TextButton", {
    Name = "NOVA_Bubble",
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0.05, 0, 0.5, 0),
    BackgroundColor3 = Theme.Purple,
    Text = "N",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 21,
    Visible = false,
    Active = true,
    AutoButtonColor = true,
}, gui)
Round(Bubble, 27)

local function resizePanel()
    local size = getViewport()
    panelWidth = math.max(300, math.min(620, size.X - 24))
    panelHeight = math.max(360, math.min(600, size.Y - 36))
    Main.Size = UDim2.fromOffset(panelWidth, panelHeight)
    Sidebar.Size = UDim2.new(0, 100, 1, -82)
    Content.Size = UDim2.new(1, -128, 1, -84)
end

function N.positionFps(position)
    local margin = 12
    if position == "Top Left" then
        fpsFrame.AnchorPoint = Vector2.new(0, 0)
        fpsFrame.Position = UDim2.fromOffset(margin, margin)
    elseif position == "Top Right" then
        fpsFrame.AnchorPoint = Vector2.new(1, 0)
        fpsFrame.Position = UDim2.new(1, -margin, 0, margin)
    elseif position == "Bottom Left" then
        fpsFrame.AnchorPoint = Vector2.new(0, 1)
        fpsFrame.Position = UDim2.new(0, margin, 1, -margin)
    elseif position == "Bottom Right" then
        fpsFrame.AnchorPoint = Vector2.new(1, 1)
        fpsFrame.Position = UDim2.new(1, -margin, 1, -margin)
    end
end

-- Compact remains available as a compatibility function, but the compact UI option is removed.
function N.applyCompact()
    resizePanel()
end

function N.applyFloating()
    if not State.floatingButton then
        Bubble.Visible = false
        Main.Visible = true
    end
end

function N.applyTheme(name)
    local nextTheme = N.ThemePresets[name]
    if type(nextTheme) ~= "table" then return end

    local colorMap = {}
    for key, oldColor in pairs(Theme) do
        local newColor = nextTheme[key]
        if newColor then colorMap[oldColor] = newColor end
    end

    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("GuiObject") then
            local replacement = colorMap[object.BackgroundColor3]
            if replacement then object.BackgroundColor3 = replacement end
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local replacement = colorMap[object.TextColor3]
            if replacement then object.TextColor3 = replacement end
        end
        if object:IsA("UIStroke") then
            local replacement = colorMap[object.Color]
            if replacement then object.Color = replacement end
        end
        if object:IsA("ScrollingFrame") then
            object.ScrollBarImageColor3 = nextTheme.Purple or Theme.Purple
        end
    end

    for key, value in pairs(nextTheme) do Theme[key] = value end
    State.theme = name
end

-- Drag only from the title area, never from the minimize/close buttons.
local dragging = false
local dragInput, dragStart, startPosition
local titleDragArea = Create("TextButton", {
    Name = "HeaderDragArea",
    Size = UDim2.new(1, -150, 1, 0),
    Position = UDim2.fromOffset(0, 0),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 2,
}, Header)

N.track(titleDragArea.InputBegan:Connect(function(input)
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
    if not dragging then return end
    local isMouseMove = input.UserInputType == Enum.UserInputType.MouseMovement
    local isActiveTouch = dragInput and input == dragInput
    if isMouseMove or isActiveTouch then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end))

N.track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or (dragInput and input == dragInput) then
        dragging = false
        dragInput = nil
    end
end))

-- Bubble drag: a drag must not be interpreted as a tap.
local bubbleDragging = false
local bubbleMoved = false
local bubbleStart, bubblePosition, bubbleTouch
N.track(Bubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragging = true
        bubbleMoved = false
        bubbleStart = input.Position
        bubblePosition = Bubble.Position
        if input.UserInputType == Enum.UserInputType.Touch then bubbleTouch = input end
    end
end))

N.track(UIS.InputChanged:Connect(function(input)
    if not bubbleDragging then return end
    local isMouseMove = input.UserInputType == Enum.UserInputType.MouseMovement
    local isActiveTouch = bubbleTouch and input == bubbleTouch
    if isMouseMove or isActiveTouch then
        local delta = input.Position - bubbleStart
        if math.abs(delta.X) + math.abs(delta.Y) > 7 then bubbleMoved = true end
        Bubble.Position = UDim2.new(
            bubblePosition.X.Scale, bubblePosition.X.Offset + delta.X,
            bubblePosition.Y.Scale, bubblePosition.Y.Offset + delta.Y
        )
    end
end))

N.track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or (bubbleTouch and input == bubbleTouch) then
        bubbleDragging = false
        bubbleTouch = nil
    end
end))

Minimize.Activated:Connect(function()
    if not State.floatingButton then return end
    Main.Visible = false
    Bubble.Visible = true
end)

Bubble.Activated:Connect(function()
    if bubbleMoved then
        bubbleMoved = false
        return
    end
    Main.Visible = true
    Bubble.Visible = false
end)

Close.Activated:Connect(function()
    if N.unload then
        N.unload()
    else
        gui:Destroy()
    end
end)

N.track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    resizePanel()
    local camera = Workspace.CurrentCamera
    if camera then
        N.track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(resizePanel))
    end
end))
if Workspace.CurrentCamera then
    N.track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizePanel))
end

N.positionFps(State.fpsPosition)
N.applyFloating()
resizePanel()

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
