-- NOVA/esp.lua — ESP otimizado (Highlight, Billboard, Box, Tracer)
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State
local Theme = N.Theme

local player = Players.LocalPlayer
local EspCache = {}

-- ESP não precisa rodar a 60 FPS; 30 Hz reduz bastante o custo em mobile.
local ESP_INTERVAL = 1 / 30
local espAccum = 0

-- Cria no máximo alguns objetos por atualização. Sem isso, ligar o ESP com
-- muitos jogadores cria dezenas de Highlights/Billboards de uma vez e trava.
local MAX_NEW_OBJECTS_PER_UPDATE = 4

local function espCleanup(plr)
    local e = EspCache[plr]
    if not e then return end
    if e.highlight then pcall(function() e.highlight:Destroy() end) end
    if e.billboard then pcall(function() e.billboard:Destroy() end) end
    if e.box and e.box.Remove then pcall(function() e.box:Remove() end) end
    if e.tracer and e.tracer.Remove then pcall(function() e.tracer:Remove() end) end
    EspCache[plr] = nil
end

-- ─────────────────────────────────────────────────────────────
-- Criação sob demanda: nada é criado se a função correspondente
-- estiver desligada (evita Highlights/Billboards/Drawings ociosos).
-- ─────────────────────────────────────────────────────────────
local function ensureHighlight(e)
    if e.highlight then return end
    local h = Instance.new("Highlight")
    h.FillColor = Theme.Purple
    h.FillTransparency = 0.7
    h.OutlineColor = Theme.Purple
    h.OutlineTransparency = 0
    h.Enabled = false
    h.Parent = e.character
    e.highlight = h
end

local function ensureBillboard(e, head, plr)
    if e.billboard then
        if e.billboard.Parent ~= head then
            e.billboard.Adornee = head
            e.billboard.Parent = head
        end
        return
    end

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(180, 66)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.Adornee = head
    bb.Enabled = false

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 12
    nameLabel.TextColor3 = Theme.White
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.Text = plr.Name
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0, 14)
    distLabel.Position = UDim2.fromOffset(0, 22)
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 10
    distLabel.TextColor3 = Theme.White
    distLabel.TextStrokeTransparency = 0.2
    distLabel.Parent = bb

    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(0.6, 0, 0, 5)
    hpBg.Position = UDim2.new(0.2, 0, 0, 40)
    hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = bb
    Instance.new("UICorner", hpBg).CornerRadius = UDim.new(1, 0)

    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 1, 0)
    healthBar.BackgroundColor3 = Theme.Green
    healthBar.BorderSizePixel = 0
    healthBar.Parent = hpBg
    Instance.new("UICorner", healthBar).CornerRadius = UDim.new(1, 0)

    e.billboard = bb
    e.nameLabel = nameLabel
    e.distLabel = distLabel
    e.hpBg = hpBg
    e.healthBar = healthBar

    bb.Parent = head
end

local function ensureBox(e)
    if e.box or e.boxFailed then return end
    if not Drawing then e.boxFailed = true; return end
    local ok, obj = pcall(Drawing.new, "Square")
    if not ok or not obj then e.boxFailed = true; return end
    obj.Thickness = 1
    obj.Color = Theme.Purple
    obj.Filled = false
    obj.Visible = false
    e.box = obj
end

local function ensureTracer(e)
    if e.tracer or e.tracerFailed then return end
    if not Drawing then e.tracerFailed = true; return end
    local ok, obj = pcall(Drawing.new, "Line")
    if not ok or not obj then e.tracerFailed = true; return end
    obj.Thickness = 1
    obj.Color = Theme.Purple
    obj.Transparency = 0.7
    obj.Visible = false
    e.tracer = obj
end

local function espEnsure(plr)
    local char = plr.Character
    if not char then return nil end

    local e = EspCache[plr]
    if e and e.character == char then return e end
    if e then espCleanup(plr) end

    e = { character = char }
    EspCache[plr] = e
    return e
end

local function espUpdate(dt)
    local anyEsp = State.playerEsp or State.nameEsp or State.boxEsp
        or State.healthEsp or State.distanceEsp or State.tracerEsp

    if not anyEsp then
        if next(EspCache) ~= nil then
            for plr in pairs(EspCache) do espCleanup(plr) end
        end
        espAccum = 0
        return
    end

    espAccum = espAccum + (dt or 1 / 60)
    if espAccum < ESP_INTERVAL then return end
    espAccum = 0

    local camera = Workspace.CurrentCamera
    if not camera then return end
    local cameraPos = camera.CFrame.Position
    local setupBudget = MAX_NEW_OBJECTS_PER_UPDATE

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local e = espEnsure(plr)
            if e and e.character == plr.Character then
                local char = e.character
                local head = char:FindFirstChild("Head")
                local hrp  = char:FindFirstChild("HumanoidRootPart")
                local hum  = char:FindFirstChildOfClass("Humanoid")

                -- Highlight (Player ESP)
                if State.playerEsp then
                    if not e.highlight and setupBudget > 0 then
                        ensureHighlight(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.highlight then
                        e.highlight.Enabled = true
                        e.highlight.FillColor = Theme.Purple
                        e.highlight.OutlineColor = Theme.Purple
                    end
                elseif e.highlight then
                    e.highlight.Enabled = false
                end

                -- Billboard (nome / distância / vida)
                local wantBillboard = State.nameEsp or State.distanceEsp or State.healthEsp
                if wantBillboard and head then
                    if e.billboard then
                        ensureBillboard(e, head, plr)
                    elseif setupBudget > 0 then
                        ensureBillboard(e, head, plr)
                        setupBudget = setupBudget - 1
                    end
                end

                if e.billboard then
                    e.billboard.Enabled = wantBillboard and head ~= nil
                    e.nameLabel.Visible = State.nameEsp
                    e.distLabel.Visible = State.distanceEsp and hrp ~= nil
                    if e.hpBg then
                        e.hpBg.Visible = State.healthEsp and hum ~= nil
                    end

                    if e.billboard.Enabled then
                        if State.distanceEsp and hrp then
                            local dist = math.floor((cameraPos - hrp.Position).Magnitude)
                            local txt = dist .. " studs"
                            if e.distLabel.Text ~= txt then e.distLabel.Text = txt end
                        end
                        if State.healthEsp and hum then
                            local maxHealth = hum.MaxHealth
                            local pct = maxHealth > 0
                                and math.clamp(hum.Health / maxHealth, 0, 1)
                                or 0
                            e.healthBar.Size = UDim2.new(pct, 0, 1, 0)
                            e.healthBar.BackgroundColor3 = Color3.fromRGB(
                                math.floor(255 * (1 - pct)), math.floor(255 * pct), 60
                            )
                        end
                    end
                end

                -- Box
                if State.boxEsp then
                    if not e.box and not e.boxFailed and setupBudget > 0 then
                        ensureBox(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.box then
                        if head and hrp then
                            local hP, hOn = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
                            local fP, fOn = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                            if hOn and fOn and hP.Z > 0 and fP.Z > 0 then
                                local topY = math.min(hP.Y, fP.Y)
                                local botY = math.max(hP.Y, fP.Y)
                                local h    = botY - topY
                                local w    = h * 0.5
                                e.box.Size = Vector2.new(w, h)
                                e.box.Position = Vector2.new(hP.X - w / 2, topY)
                                e.box.Color = Theme.Purple
                                e.box.Visible = true
                            else
                                e.box.Visible = false
                            end
                        else
                            e.box.Visible = false
                        end
                    end
                elseif e.box then
                    e.box.Visible = false
                end

                -- Tracer
                if State.tracerEsp then
                    if not e.tracer and not e.tracerFailed and setupBudget > 0 then
                        ensureTracer(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.tracer then
                        if head then
                            local sP, onScreen = camera:WorldToViewportPoint(head.Position)
                            if onScreen and sP.Z > 0 then
                                local vs = camera.ViewportSize
                                e.tracer.From = Vector2.new(vs.X / 2, vs.Y)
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
                elseif e.tracer then
                    e.tracer.Visible = false
                end
            end
        end
    end

    for plr in pairs(EspCache) do
        if not plr.Parent or not plr.Character then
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
