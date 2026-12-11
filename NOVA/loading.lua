-- NOVA/loading.lua — tela de carregamento profissional
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Players      = game:GetService("Players")
local N            = getgenv().NOVA

local gui = Instance.new("ScreenGui")
gui.Name = "NOVA_Loading"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999

local parentOk = false
if typeof(gethui) == "function" then
    parentOk = pcall(function() gui.Parent = gethui() end)
end
if not parentOk then
    parentOk = pcall(function() gui.Parent = CoreGui end)
end
if not parentOk then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = N.Theme.Background
root.BorderSizePixel = 0
root.BackgroundTransparency = 1
root.Parent = gui

local logo = Instance.new("TextLabel")
logo.Name = "Logo"
logo.Size = UDim2.new(1, 0, 0, 80)
logo.Position = UDim2.new(0.5, 0, 0.35, 0)
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.BackgroundTransparency = 1
logo.Text = "NOVA"
logo.TextColor3 = N.Theme.Accent
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 48
logo.TextTransparency = 1
logo.Parent = root

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, 0, 0, 20)
subtitle.Position = UDim2.new(0.5, 0, 0.43, 0)
subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
subtitle.BackgroundTransparency = 1
subtitle.Text = "MOBILE PANEL"
subtitle.TextColor3 = N.Theme.Muted
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 12
subtitle.TextTransparency = 1
subtitle.Parent = root

local barBg = Instance.new("Frame")
barBg.Name = "BarBackground"
barBg.Size = UDim2.new(0, 220, 0, 6)
barBg.Position = UDim2.new(0.5, 0, 0.55, 0)
barBg.AnchorPoint = Vector2.new(0.5, 0.5)
barBg.BackgroundColor3 = N.Theme.Surface
barBg.BorderSizePixel = 0
barBg.Parent = root

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(1, 0)
barBgCorner.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Name = "BarFill"
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = N.Theme.Accent
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local percentLabel = Instance.new("TextLabel")
percentLabel.Size = UDim2.new(0, 220, 0, 20)
percentLabel.Position = UDim2.new(0.5, 0, 0.61, 0)
percentLabel.AnchorPoint = Vector2.new(0.5, 0.5)
percentLabel.BackgroundTransparency = 1
percentLabel.Text = "0%"
percentLabel.TextColor3 = N.Theme.Text
percentLabel.Font = Enum.Font.GothamBold
percentLabel.TextSize = 14
percentLabel.TextTransparency = 1
percentLabel.Parent = root

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0.5, 0, 0.67, 0)
statusLabel.AnchorPoint = Vector2.new(0.5, 0.5)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Initializing..."
statusLabel.TextColor3 = N.Theme.Muted
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextTransparency = 1
statusLabel.Parent = root

local function tween(object, properties, duration)
    local info = TweenInfo.new(duration or 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local t = TweenService:Create(object, info, properties)
    t:Play()
    return t
end

-- Fade-in inicial
tween(root, { BackgroundTransparency = 0 }, 0.4)
tween(logo, { TextTransparency = 0 }, 0.5)
tween(subtitle, { TextTransparency = 0 }, 0.5)
tween(percentLabel, { TextTransparency = 0 }, 0.5)
tween(statusLabel, { TextTransparency = 0 }, 0.5)

local Loading = {}
Loading._gui          = gui
Loading._root         = root
Loading._barFill      = barFill
Loading._percentLabel = percentLabel
Loading._statusLabel  = statusLabel
Loading._finished     = false

function Loading.setProgress(percent, status)
    if Loading._finished then return end
    percent = math.clamp(percent, 0, 100)
    Loading._percentLabel.Text = string.format("%d%%", math.floor(percent))
    if status then
        Loading._statusLabel.Text = status
    end
    tween(Loading._barFill, { Size = UDim2.fromScale(percent / 100, 1) }, 0.3)
end

function Loading.finish()
    if Loading._finished then return end
    Loading._finished = true
    Loading.setProgress(100, "Done")
    task.wait(0.3)
    tween(root, { BackgroundTransparency = 1 }, 0.4)
    tween(logo, { TextTransparency = 1 }, 0.3)
    tween(subtitle, { TextTransparency = 1 }, 0.3)
    tween(percentLabel, { TextTransparency = 1 }, 0.3)
    tween(statusLabel, { TextTransparency = 1 }, 0.3)
    task.wait(0.5)
    if gui then
        gui:Destroy()
    end
    Loading._gui = nil
end

N.Loading = Loading