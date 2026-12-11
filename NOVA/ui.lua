-- NOVA/ui.lua — painel mobile redesenhado
local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local Workspace  = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local N     = getgenv().NOVA
local Theme = N.Theme
local State = N.State
local Create, Round, Stroke = N.Create, N.Round, N.Stroke
local player = Players.LocalPlayer

local function getViewport()
    local camera = Workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(400, 700)
end

-- ─────────────────────────────────────────────────────────────
-- ScreenGui
-- ─────────────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "NOVA_Mobile_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local attached = false
if typeof(gethui) == "function" then
    attached = pcall(function() gui.Parent = gethui() end)
end
if not attached then
    attached = pcall(function() gui.Parent = CoreGui end)
end
if not attached then
    gui.Parent = player:WaitForChild("PlayerGui")
end

-- ─────────────────────────────────────────────────────────────
-- Dimensões responsivas
-- ─────────────────────────────────────────────────────────────
local vp = getViewport()
local panelWidth  = math.max(300, math.min(420, vp.X - 24))
local panelHeight = math.max(360, math.min(540, vp.Y - 36))

-- ─────────────────────────────────────────────────────────────
-- Main panel
-- ─────────────────────────────────────────────────────────────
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
local mainStroke = Stroke(Main, Theme.Outline, 1, 0.35)

-- Sombra suave (fake shadow)
local shadow = Create("Frame", {
    Name = "Shadow",
    Size = UDim2.new(1, 12, 1, 12),
    Position = UDim2.fromOffset(-6, -6),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.7,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Main)
Round(shadow, 20)

-- ─────────────────────────────────────────────────────────────
-- Header
-- ─────────────────────────────────────────────────────────────
local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, Main)

local title = Create("TextLabel", {
    Size = UDim2.new(1, -140, 0, 28),
    Position = UDim2.fromOffset(18, 8),
    BackgroundTransparency = 1,
    Text = "NOVA",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

Create("TextLabel", {
    Size = UDim2.new(1, -140, 0, 14),
    Position = UDim2.fromOffset(19, 36),
    BackgroundTransparency = 1,
    Text = "MOBILE PANEL",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local Minimize = Create("TextButton", {
    Name = "Minimize",
    Size = UDim2.fromOffset(38, 36),
    Position = UDim2.new(1, -94, 0, 14),
    BackgroundColor3 = Theme.Surface,
    Text = "−",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = false,
    ZIndex = 3,
}, Header)
Round(Minimize, 9)
Stroke(Minimize, Theme.Outline, 1, 0.45)

local Close = Create("TextButton", {
    Name = "Close",
    Size = UDim2.fromOffset(38, 36),
    Position = UDim2.new(1, -50, 0, 14),
    BackgroundColor3 = Theme.Danger,
    Text = "×",
    TextColor3 = Theme.Text,
    Font = Enum.Font.Gotham,
    TextSize = 22,
    AutoButtonColor = false,
    ZIndex = 3,
}, Header)
Round(Close, 9)
Stroke(Close, Theme.Outline, 1, 0.45)

-- Animação hover/press dos botões do header
local function bindButtonFx(btn)
    N.track(btn.MouseEnter:Connect(function()
        N.tween(btn, { BackgroundColor3 = btn == Close and Theme.Danger or Theme.Accent }, 0.15)
    end))
    N.track(btn.MouseLeave:Connect(function()
        N.tween(btn, { BackgroundColor3 = btn == Close and Theme.Danger or Theme.Surface }, 0.15)
    end))
    N.track(btn.MouseButton1Down:Connect(function()
        N.tween(btn, { Size = UDim2.fromOffset(34, 32) }, 0.08)
    end))
    N.track(btn.MouseButton1Up:Connect(function()
        N.tween(btn, { Size = UDim2.fromOffset(38, 36) }, 0.12)
    end))
end
bindButtonFx(Minimize)
bindButtonFx(Close)

-- ─────────────────────────────────────────────────────────────
-- Sidebar
-- ─────────────────────────────────────────────────────────────
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 92, 1, -80),
    Position = UDim2.fromOffset(10, 72),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Main)
Round(Sidebar, 12)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)

-- ─────────────────────────────────────────────────────────────
-- Content (ScrollingFrame)
-- ─────────────────────────────────────────────────────────────
local Content = Create("ScrollingFrame", {
    Name = "Content",
    Size = UDim2.new(1, -116, 1, -82),
    Position = UDim2.fromOffset(110, 74),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ClipsDescendants = true,
}, Main)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 14),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 8),
}, Content)

Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Content)

-- ─────────────────────────────────────────────────────────────
-- FPS Monitor
-- ─────────────────────────────────────────────────────────────
local fpsFrame = Create("Frame", {
    Name = "FPSMonitor",
    Size = UDim2.fromOffset(120, 54),
    Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Visible = State.fpsCounter,
}, gui)
Round(fpsFrame, 10)
Stroke(fpsFrame, Theme.Accent, 1, 0.45)

local fpsLabel = Create("TextLabel", {
    Size = UDim2.new(1, -12, 0, 24),
    Position = UDim2.fromOffset(7, 4),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
}, fpsFrame)

local ftLabel = Create("TextLabel", {
    Size = UDim2.new(1, -12, 0, 13),
    Position = UDim2.fromOffset(7, 29),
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
    Position = UDim2.new(0, 7, 1, -5),
    BackgroundColor3 = Theme.Success,
    BorderSizePixel = 0,
    Visible = State.perfGraph,
}, fpsFrame)
Round(perfBar, 2)

-- ─────────────────────────────────────────────────────────────
-- Bubble (botão flutuante)
-- ─────────────────────────────────────────────────────────────
local Bubble = Create("TextButton", {
    Name = "NOVA_Bubble",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0.05, 0, 0.5, 0),
    BackgroundColor3 = Theme.Accent,
    Text = "N",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    Visible = false,
    Active = true,
    AutoButtonColor = false,
}, gui)
Round(Bubble, 26)
Stroke(Bubble, Theme.AccentGlow, 1, 0.3)

-- ─────────────────────────────────────────────────────────────
-- Resize / compact layout
-- ─────────────────────────────────────────────────────────────
local function applyLayout()
    local compact = State.compact == true
    local sidebarWidth = compact and 64 or 92
    local contentX = sidebarWidth + (compact and 12 or 18)
    Sidebar.Size    = UDim2.new(0, sidebarWidth, 1, -80)
    Content.Position = UDim2.fromOffset(contentX, 74)
    Content.Size    = UDim2.new(1, -(contentX + 6), 1, -82)
end

local function resizePanel()
    local size = getViewport()
    panelWidth  = math.max(300, math.min(420, size.X - 24))
    panelHeight = math.max(360, math.min(540, size.Y - 36))
    Main.Size = UDim2.fromOffset(panelWidth, panelHeight)
    applyLayout()
end

-- ─────────────────────────────────────────────────────────────
-- FPS position
-- ─────────────────────────────────────────────────────────────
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

-- ─────────────────────────────────────────────────────────────
-- Floating button control
-- ─────────────────────────────────────────────────────────────
function N.applyFloating()
    if State.floatingButton then
        Bubble.Visible = not Main.Visible
    else
        Bubble.Visible = false
        Main.Visible = true
    end
end

-- ─────────────────────────────────────────────────────────────
-- Theme switching
-- ─────────────────────────────────────────────────────────────
-- Compara por valor (Color3 usa __eq) em vez de usar Color3 como chave de
-- tabela, que não é confiável em todos os executores.
local function isColor(value)
    if typeof(value) == "Color3" then return true end
    return type(value) == "table" and value.R ~= nil and value.G ~= nil and value.B ~= nil
end

function N.applyTheme(name)
    local nextTheme = N.ThemePresets[name]
    if type(nextTheme) ~= "table" then return end

    local function replacementFor(current)
        if not isColor(current) then return nil end
        for key, oldColor in pairs(Theme) do
            if current == oldColor then
                local newColor = nextTheme[key]
                if newColor then return newColor end
            end
        end
        return nil
    end

    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("GuiObject") then
            local replacement = replacementFor(object.BackgroundColor3)
            if replacement then object.BackgroundColor3 = replacement end
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local replacement = replacementFor(object.TextColor3)
            if replacement then object.TextColor3 = replacement end
            local strokeReplacement = replacementFor(object.TextStrokeColor3)
            if strokeReplacement then object.TextStrokeColor3 = strokeReplacement end
        end
        if object:IsA("UIStroke") then
            local replacement = replacementFor(object.Color)
            if replacement then object.Color = replacement end
        end
        if object:IsA("ScrollingFrame") then
            object.ScrollBarImageColor3 = nextTheme.Accent or Theme.Accent
        end
    end

    for key, value in pairs(nextTheme) do
        Theme[key] = value
    end
    State.theme = name
end

function N.applyCompact()
    resizePanel()
end

-- ─────────────────────────────────────────────────────────────
-- Drag do painel (somente pelo cabeçalho)
-- ─────────────────────────────────────────────────────────────
local dragging = false
local dragInput, dragStart, startPosition

local titleDragArea = Create("TextButton", {
    Name = "HeaderDragArea",
    Size = UDim2.new(1, -140, 1, 0),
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

-- ─────────────────────────────────────────────────────────────
-- Drag do Bubble
-- ─────────────────────────────────────────────────────────────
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
        if input.UserInputType == Enum.UserInputType.Touch then
            bubbleTouch = input
        end
    end
end))

N.track(UIS.InputChanged:Connect(function(input)
    if not bubbleDragging then return end
    local isMouseMove = input.UserInputType == Enum.UserInputType.MouseMovement
    local isActiveTouch = bubbleTouch and input == bubbleTouch
    if isMouseMove or isActiveTouch then
        local delta = input.Position - bubbleStart
        if math.abs(delta.X) + math.abs(delta.Y) > 7 then
            bubbleMoved = true
        end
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

-- ─────────────────────────────────────────────────────────────
-- Minimize / Restore / Close com animações
-- ─────────────────────────────────────────────────────────────
local function animateMinimize()
    if not State.floatingButton then return end
    N.tween(Main, { Size = UDim2.fromOffset(0, 0) }, 0.2)
    task.wait(0.2)
    Main.Visible = false
    Main.Size = UDim2.fromOffset(panelWidth, panelHeight)
    Bubble.Visible = true
    Bubble.Size = UDim2.fromOffset(0, 0)
    N.tween(Bubble, { Size = UDim2.fromOffset(52, 52) }, 0.25)
end

local function animateRestore()
    Bubble.Visible = false
    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)
    N.tween(Main, { Size = UDim2.fromOffset(panelWidth, panelHeight) }, 0.25)
end

Minimize.Activated:Connect(animateMinimize)
Bubble.Activated:Connect(function()
    if bubbleMoved then
        bubbleMoved = false
        return
    end
    animateRestore()
end)

Close.Activated:Connect(function()
    if N.unload then
        N.unload()
    else
        gui:Destroy()
    end
end)

-- ─────────────────────────────────────────────────────────────
-- Responsividade: camera / viewport
-- ─────────────────────────────────────────────────────────────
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

-- ─────────────────────────────────────────────────────────────
-- Inicialização
-- ─────────────────────────────────────────────────────────────
N.positionFps(State.fpsPosition)
N.applyFloating()
resizePanel()

-- Expor referências para outros módulos
N.gui      = gui
N.Main     = Main
N.Header   = Header
N.Sidebar  = Sidebar
N.Content  = Content
N.fpsFrame = fpsFrame
N.fpsLabel = fpsLabel
N.ftLabel  = ftLabel
N.perfBar  = perfBar
N.Bubble   = Bubble
N.Minimize = Minimize
N.Close    = Close

-- Animação de entrada do painel
Main.Size = UDim2.fromOffset(0, 0)
N.tween(Main, { Size = UDim2.fromOffset(panelWidth, panelHeight) }, 0.3, Enum.EasingStyle.Back)