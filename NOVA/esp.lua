-- NOVA/esp.lua — ESP (Highlight, Billboard, Box, Tracer)
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State
local Theme = N.Theme

local player = Players.LocalPlayer
local EspCache = {}

local function espCleanup(plr)
    local e = EspCache[plr]
    if not e then return end
    if e.highlight then pcall(function() e.highlight:Destroy() end) end
    if e.billboard then pcall(function() e.billboard:Destroy() end) end
    if e.box and e.box.Remove then pcall(function() e.box:Remove() end) end
    if e.tracer and e.tracer.Remove then pcall(function() e.tracer:Remove() end) end
    EspCache[plr] = nil
end

local function espEnsure(plr)
    local char = plr.Character
    if not char then return nil end
    local head = char:FindFirstChild("Head")
    if not head then return nil end

    local e = EspCache[plr]
    if e and e.character == char and e.billboard and e.billboard.Parent == head then
        return e
    end
    if e then espCleanup(plr) end

    e = { character = char }

    e.highlight = Instance.new("Highlight")
    e.highlight.FillColor = Theme.Purple
    e.highlight.FillTransparency = 0.7
    e.highlight.OutlineColor = Theme.Purple
    e.highlight.OutlineTransparency = 0
    e.highlight.Enabled = false
    e.highlight.Parent = char

    e.billboard = Instance.new("BillboardGui")
    e.billboard.Size = UDim2.fromOffset(180, 66)
    e.billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
    e.billboard.AlwaysOnTop = true
    e.billboard.LightInfluence = 0
    e.billboard.Adornee = head
    e.billboard.Enabled = false

    e.nameLabel = Instance.new("TextLabel")
    e.nameLabel.Size = UDim2.new(1,0,0,20)
    e.nameLabel.BackgroundTransparency = 1
    e.nameLabel.Font = Enum.Font.GothamBold
    e.nameLabel.TextSize = 12
    e.nameLabel.TextColor3 = Theme.White
    e.nameLabel.TextStrokeTransparency = 0.2
    e.nameLabel.Text = plr.Name
    e.nameLabel.Parent = e.billboard

    e.distLabel = Instance.new("TextLabel")
    e.distLabel.Size = UDim2.new(1,0,0,14)
    e.distLabel.Position = UDim2.fromOffset(0,22)
    e.distLabel.BackgroundTransparency = 1
    e.distLabel.Font = Enum.Font.Gotham
    e.distLabel.TextSize = 10
    e.distLabel.TextColor3 = Theme.White
    e.distLabel.TextStrokeTransparency = 0.2
    e.distLabel.Parent = e.billboard

    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(0.6,0,0,5)
    hpBg.Position = UDim2.new(0.2,0,0,40)
    hpBg.BackgroundColor3 = Color3.fromRGB(30,30,35)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = e.billboard
    Instance.new("UICorner", hpBg).CornerRadius = UDim.new(1,0)
    e.hpBg = hpBg

    e.healthBar = Instance.new("Frame")
    e.healthBar.Size = UDim2.new(1,0,1,0)
    e.healthBar.BackgroundColor3 = Theme.Green
    e.healthBar.BorderSizePixel = 0
    e.healthBar.Parent = hpBg
    Instance.new("UICorner", e.healthBar).CornerRadius = UDim.new(1,0)

    e.billboard.Parent = head

    if Drawing then
        e.box = Drawing.new("Square")
        e.box.Thickness = 1
        e.box.Color = Theme.Purple
        e.box.Filled = false
        e.box.Visible = false

        e.tracer = Drawing.new("Line")
        e.tracer.Thickness = 1
        e.tracer.Color = Theme.Purple
        e.tracer.Transparency = 0.7
        e.tracer.Visible = false
    end

    EspCache[plr] = e
    return e
end

local function espUpdate()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local anyEsp = State.playerEsp or State.nameEsp or State.boxEsp
        or State.healthEsp or State.distanceEsp or State.tracerEsp

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local e = EspCache[plr]
            if anyEsp then e = espEnsure(plr) end

            if e and e.character == plr.Character then
                local char = e.character
                local head = char:FindFirstChild("Head")
                local hrp  = char:FindFirstChild("HumanoidRootPart")
                local hum  = char:FindFirstChildOfClass("Humanoid")

                if e.highlight then
                    e.highlight.Enabled = State.playerEsp
                    e.highlight.FillColor = Theme.Purple
                    e.highlight.OutlineColor = Theme.Purple
                end

                if e.billboard then
                    e.billboard.Enabled = State.nameEsp or State.distanceEsp or State.healthEsp
                    e.nameLabel.Visible = State.nameEsp
                    e.distLabel.Visible = State.distanceEsp and hrp ~= nil
                    if e.hpBg then
                        e.hpBg.Visible = State.healthEsp and hum ~= nil
                    end

                    if State.distanceEsp and hrp then
                        local dist = math.floor((camera.CFrame.Position - hrp.Position).Magnitude)
                        local txt = dist .. " studs"
                        if e.distLabel.Text ~= txt then e.distLabel.Text = txt end
                    end
                    if State.healthEsp and hum then
                        local pct = math.clamp(hum.Health/hum.MaxHealth, 0, 1)
                        e.healthBar.Size = UDim2.new(pct,0,1,0)
                        e.healthBar.BackgroundColor3 = Color3.fromRGB(
                            math.floor(255*(1-pct)), math.floor(255*pct), 60
                        )
                    end
                end

                if e.box then
                    if State.boxEsp and head and hrp then
                        local hP, hOn = camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.7,0))
                        local fP, fOn = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
                        if hOn and fOn and hP.Z > 0 and fP.Z > 0 then
                            local topY = math.min(hP.Y, fP.Y)
                            local botY = math.max(hP.Y, fP.Y)
                            local h    = botY - topY
                            local w    = h * 0.5
                            e.box.Size = Vector2.new(w, h)
                            e.box.Position = Vector2.new(hP.X - w/2, topY)
                            e.box.Color = Theme.Purple
                            e.box.Visible = true
                        else
                            e.box.Visible = false
                        end
                    else
                        e.box.Visible = false
                    end
                end

                if e.tracer then
                    if State.tracerEsp and head then
                        local sP, onScreen = camera:WorldToViewportPoint(head.Position)
                        if onScreen and sP.Z > 0 then
                            local vs = camera.ViewportSize
                            e.tracer.From = Vector2.new(vs.X/2, vs.Y)
                            e.tracer.To = Vector2.new(sP.X, sP.Y)
                            e.tracer.Color = Theme.Purple
                            e.tracer.Visible = true
                        else
                            e.tracer.Visible = false
                        end
                    else
                        e.tracer.Visible = false
                    end
                end
            end
        end
    end

    for plr in pairs(EspCache) do
        if not plr.Parent or not plr.Character or not anyEsp then
            espCleanup(plr)
        end
    end
end

N.track(Players.PlayerRemoving:Connect(function(plr) espCleanup(plr) end))

N.esp = {
    update = espUpdate,
    cleanup = function()
        for plr in pairs(EspCache) do espCleanup(plr) end
    end,
}