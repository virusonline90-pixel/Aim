-- NOVA/esp.lua — ESP estilo Free Fire
-- Corner box, billboard compacto, health bar com gradiente, tracer fino.
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State
local Theme = N.Theme

local player = Players.LocalPlayer
local EspCache = {}

local ESP_INTERVAL = 1 / 30
local espAccum = 0
local MAX_NEW_OBJECTS_PER_UPDATE = 4

-- Tamanho do braço do "L" de cada canto do box.
local CORNER_RATIO = 0.28
local CORNER_MIN   = 4

-- ─────────────────────────────────────────────────────────────
-- Cleanup
-- ─────────────────────────────────────────────────────────────
local function espCleanup(plr)
    local e = EspCache[plr]
    if not e then return end
    if e.highlight then pcall(function() e.highlight:Destroy() end) end
    if e.billboard then pcall(function() e.billboard:Destroy() end) end
    if e.corners then
        for i = 1, #e.corners do
            pcall(function() e.corners[i]:Remove() end)
        end
    end
    if e.tracer and e.tracer.Remove then pcall(function() e.tracer:Remove() end) end
    EspCache[plr] = nil
end

-- ─────────────────────────────────────────────────────────────
-- Highlight (outline sutil, não blob colorido)
-- ─────────────────────────────────────────────────────────────
local function ensureHighlight(e)
    if e.highlight then return end
    local h = Instance.new("Highlight")
    h.FillColor = Theme.Accent
    h.FillTransparency = 0.9
    h.OutlineColor = Theme.Accent
    h.OutlineTransparency = 0.05
    h.Enabled = false
    h.Parent = e.character
    e.highlight = h
end

-- ─────────────────────────────────────────────────────────────
-- Billboard compacto (nome + distância na mesma linha,
-- barra de vida fina + HP numérico abaixo)
-- ─────────────────────────────────────────────────────────────
local function ensureBillboard(e, head, plr)
    if e.billboard then
        if e.billboard.Parent ~= head then
            e.billboard.Adornee = head
            e.billboard.Parent = head
        end
        return
    end

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(140, 44)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 2.4, 0)
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.Adornee = head
    bb.Enabled = false

    -- Nome (esquerda) + distância (direita) na mesma linha
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.fromOffset(100, 15)
    nameLabel.Position = UDim2.fromOffset(0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 11
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.Text = plr.Name
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.fromOffset(40, 15)
    distLabel.Position = UDim2.fromOffset(100, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.GothamMedium
    distLabel.TextSize = 10
    distLabel.TextColor3 = Color3.fromRGB(210, 210, 220)
    distLabel.TextStrokeTransparency = 0.3
    distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    distLabel.TextXAlignment = Enum.TextXAlignment.Right
    distLabel.Text = ""
    distLabel.Parent = bb

    -- Barra de vida (fundo) + stroke escuro
    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.fromOffset(80, 5)
    hpBg.Position = UDim2.fromOffset(20, 20)
    hpBg.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = bb
    Instance.new("UICorner", hpBg).CornerRadius = UDim.new(0, 2)

    local hpStroke = Instance.new("UIStroke")
    hpStroke.Color = Color3.fromRGB(0, 0, 0)
    hpStroke.Thickness = 1
    hpStroke.Transparency = 0.35
    hpStroke.Parent = hpBg

    -- Barra de vida (fill) — a cor é definida por healthColor()
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 1, 0)
    healthBar.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = hpBg
    Instance.new("UICorner", healthBar).CornerRadius = UDim.new(0, 2)

    -- HP numérico (direita da barra)
    local hpText = Instance.new("TextLabel")
    hpText.Size = UDim2.fromOffset(32, 12)
    hpText.Position = UDim2.fromOffset(104, 17)
    hpText.BackgroundTransparency = 1
    hpText.Font = Enum.Font.GothamBold
    hpText.TextSize = 10
    hpText.TextColor3 = Color3.fromRGB(255, 255, 255)
    hpText.TextStrokeTransparency = 0.2
    hpText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    hpText.TextXAlignment = Enum.TextXAlignment.Right
    hpText.Text = "100"
    hpText.Parent = bb

    e.billboard = bb
    e.nameLabel = nameLabel
    e.distLabel = distLabel
    e.hpBg      = hpBg
    e.healthBar = healthBar
    e.hpText    = hpText

    bb.Parent = head
end

-- ─────────────────────────────────────────────────────────────
-- Corner box (8 Drawing.Line: 2 por canto)
-- ─────────────────────────────────────────────────────────────
local function ensureCorners(e)
    if e.corners or e.cornersFailed then return end
    if not Drawing then e.cornersFailed = true; return end

    local corners = {}
    for i = 1, 8 do
        local ok, obj = pcall(Drawing.new, "Line")
        if not ok or not obj then
            e.cornersFailed = true
            for j = 1, #corners do
                pcall(function() corners[j]:Remove() end)
            end
            return
        end
        obj.Thickness = 1.5
        obj.Color = Theme.Accent
        obj.Transparency = 0.05
        obj.Visible = false
        corners[i] = obj
    end
    e.corners = corners
end

local function hideCorners(e)
    if not e.corners then return end
    for i = 1, 8 do
        if e.corners[i].Visible then e.corners[i].Visible = false end
    end
end

local function drawCorners(e, x1, y1, x2, y2, color)
    local corners = e.corners
    if not corners then return end

    local w = x2 - x1
    local h = y2 - y1
    if w < 2 or h < 2 then
        hideCorners(e)
        return
    end

    local cx = math.max(CORNER_MIN, w * CORNER_RATIO)
    local cy = math.max(CORNER_MIN, h * CORNER_RATIO)

    -- Top-left
    corners[1].From = Vector2.new(x1, y1)
    corners[1].To   = Vector2.new(x1 + cx, y1)
    corners[2].From = Vector2.new(x1, y1)
    corners[2].To   = Vector2.new(x1, y1 + cy)
    -- Top-right
    corners[3].From = Vector2.new(x2, y1)
    corners[3].To   = Vector2.new(x2 - cx, y1)
    corners[4].From = Vector2.new(x2, y1)
    corners[4].To   = Vector2.new(x2, y1 + cy)
    -- Bottom-left
    corners[5].From = Vector2.new(x1, y2)
    corners[5].To   = Vector2.new(x1 + cx, y2)
    corners[6].From = Vector2.new(x1, y2)
    corners[6].To   = Vector2.new(x1, y2 - cy)
    -- Bottom-right
    corners[7].From = Vector2.new(x2, y2)
    corners[7].To   = Vector2.new(x2 - cx, y2)
    corners[8].From = Vector2.new(x2, y2)
    corners[8].To   = Vector2.new(x2, y2 - cy)

    for i = 1, 8 do
        corners[i].Color = color
        corners[i].Visible = true
    end
end

-- ─────────────────────────────────────────────────────────────
-- Tracer
-- ─────────────────────────────────────────────────────────────
local function ensureTracer(e)
    if e.tracer or e.tracerFailed then return end
    if not Drawing then e.tracerFailed = true; return end
    local ok, obj = pcall(Drawing.new, "Line")
    if not ok or not obj then e.tracerFailed = true; return end
    obj.Thickness = 1
    obj.Color = Theme.Accent
    obj.Transparency = 0.55
    obj.Visible = false
    e.tracer = obj
end

-- ─────────────────────────────────────────────────────────────
-- Ensure / health color
-- ─────────────────────────────────────────────────────────────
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

-- Verde (100%) → amarelo (~55%) → vermelho (0%)
local function healthColor(pct)
    pct = math.clamp(pct, 0, 1)
    if pct > 0.55 then
        local t = (pct - 0.55) / 0.45
        return Color3.fromRGB(
            math.floor(240 - t * 160),
            math.floor(200 + t * 20),
            80
        )
    elseif pct > 0.25 then
        local t = (pct - 0.25) / 0.30
        return Color3.fromRGB(
            240,
            math.floor(120 + t * 80),
            60
        )
    else
        local t = pct / 0.25
        return Color3.fromRGB(
            240,
            math.floor(40 + t * 80),
            math.floor(40 + t * 20)
        )
    end
end

-- ─────────────────────────────────────────────────────────────
-- Update
-- ─────────────────────────────────────────────────────────────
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
    local viewport  = camera.ViewportSize
    local setupBudget = MAX_NEW_OBJECTS_PER_UPDATE

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local e = espEnsure(plr)
            if e and e.character == plr.Character then
                local char = e.character
                local head = char:FindFirstChild("Head")
                local hrp  = char:FindFirstChild("HumanoidRootPart")
                local hum  = char:FindFirstChildOfClass("Humanoid")

                -- Highlight
                if State.playerEsp then
                    if not e.highlight and setupBudget > 0 then
                        ensureHighlight(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.highlight then
                        e.highlight.Enabled = true
                        e.highlight.FillColor = Theme.Accent
                        e.highlight.OutlineColor = Theme.Accent
                    end
                elseif e.highlight then
                    e.highlight.Enabled = false
                end

                -- Billboard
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
                        local showHp = State.healthEsp and hum ~= nil
                        e.hpBg.Visible   = showHp
                        e.hpText.Visible = showHp
                    end

                    if e.billboard.Enabled then
                        if State.distanceEsp and hrp then
                            local dist = math.floor((cameraPos - hrp.Position).Magnitude)
                            local txt = dist .. "m"
                            if e.distLabel.Text ~= txt then e.distLabel.Text = txt end
                        end
                        if State.healthEsp and hum then
                            local maxHealth = hum.MaxHealth
                            local health    = hum.Health
                            local pct = maxHealth > 0
                                and math.clamp(health / maxHealth, 0, 1)
                                or 0
                            local c = healthColor(pct)
                            e.healthBar.Size = UDim2.new(pct, 0, 1, 0)
                            e.healthBar.BackgroundColor3 = c
                            e.hpText.TextColor3 = c
                            local hpTxt = tostring(math.floor(health))
                            if e.hpText.Text ~= hpTxt then e.hpText.Text = hpTxt end
                        end
                    end
                end

                -- Corner box
                if State.boxEsp then
                    if not e.corners and not e.cornersFailed and setupBudget > 0 then
                        ensureCorners(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.corners and head and hrp then
                        local hP, hOn = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
                        local fP, fOn = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.2, 0))
                        if hOn and fOn and hP.Z > 0 and fP.Z > 0 then
                            local topY = math.min(hP.Y, fP.Y)
                            local botY = math.max(hP.Y, fP.Y)
                            local h = botY - topY
                            local w = h * 0.55
                            drawCorners(
                                e,
                                hP.X - w * 0.5, topY,
                                hP.X + w * 0.5, botY,
                                Theme.Accent
                            )
                        else
                            hideCorners(e)
                        end
                    end
                elseif e.corners then
                    hideCorners(e)
                end

                -- Tracer
                if State.tracerEsp then
                    if not e.tracer and not e.tracerFailed and setupBudget > 0 then
                        ensureTracer(e)
                        setupBudget = setupBudget - 1
                    end
                    if e.tracer then
                        if hrp then
                            local sP, onScreen = camera:WorldToViewportPoint(hrp.Position)
                            if onScreen and sP.Z > 0 then
                                e.tracer.From = Vector2.new(viewport.X / 2, viewport.Y)
                                e.tracer.To   = Vector2.new(sP.X, sP.Y)
                                e.tracer.Color = Theme.Accent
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