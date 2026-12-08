-- NOVA/aim.lua — silent aim (mouse + HRP CFrame + câmera)
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local target        = nil
local aimPosition   = nil
local targetUntil   = 0
local frame         = 0
local internalCall  = false
local visibilityCache = {}

local IGNORE_ATTRS = { "Dead", "dead", "IsDead" }

local function isDeadCharacter(char)
    if not char then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return true end
    if char:FindFirstChildOfClass("ForceField") then return true end
    for _, attr in ipairs(IGNORE_ATTRS) do
        if char:GetAttribute(attr) == true then return true end
    end
    return false
end

local function getAimPart(char)
    if not char then return nil end
    local p = char:FindFirstChild(State.targetPart)
    if p and p:IsA("BasePart") and p.Transparency < 0.95 then return p end
    p = char:FindFirstChild("HumanoidRootPart")
    if p and p.Transparency < 0.95 then return p end
    p = char:FindFirstChild("Head")
    if p and p.Transparency < 0.95 then return p end
    return nil
end

local function isVisible(part)
    if not State.wallCheck then return true end
    local now = tick()
    local cached = visibilityCache[part]
    if cached and (now - cached.ts) < 0.10 then
        return cached.visible
    end

    local camera = Workspace.CurrentCamera
    local origin = camera.CFrame.Position
    local dir    = part.Position - origin
    local params = RaycastParams.new()
    local ok, ftype = pcall(function() return Enum.RaycastFilterType.Exclude end)
    params.FilterType = ok and ftype or Enum.RaycastFilterType.Blacklist
    local filter = { player.Character }
    if part.Parent then table.insert(filter, part.Parent) end
    params.FilterDescendantsInstances = filter

    internalCall = true
    local hit = Workspace:Raycast(origin, dir, params)
    internalCall = false

    local visible = hit == nil or (hit.Instance and hit.Instance:IsDescendantOf(part.Parent))
    visibilityCache[part] = { ts = now, visible = visible }
    return visible
end

local function predictedPosition(part)
    if not State.predictive then return part.Position end
    local vel = part.AssemblyLinearVelocity
    if not vel then vel = part.Velocity or Vector3.zero end
    return part.Position + vel * 0.08
end

local function scoreCandidate(part, center, camera)
    local pos, onScreen = camera:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then return nil end
    local screenDist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
    if screenDist > State.fovSize then return nil end
    if not isVisible(part) then return nil end

    if State.aimPriority == "Distance" then
        return (camera.CFrame.Position - part.Position).Magnitude
    elseif State.aimPriority == "Health" then
        local hum = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or 9999
    end
    return screenDist
end

local function candidates()
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            if char and not isDeadCharacter(char) then
                if not (State.teamCheck and plr.Team and plr.Team == player.Team) then
                    local part = getAimPart(char)
                    if part then out[#out + 1] = part end
                end
            end
        end
    end
    return out
end

local function pickTarget()
    local camera = Workspace.CurrentCamera
    local center = camera.ViewportSize * 0.5

    if target and target.Parent and targetUntil > frame then
        local score = scoreCandidate(target, center, camera)
        if score then return target end
        targetUntil = 0
    end

    local best, bestScore = nil, math.huge
    for _, part in ipairs(candidates()) do
        local score = scoreCandidate(part, center, camera)
        if score and score < bestScore then
            best, bestScore = part, score
        end
    end

    if best then
        target = best
        targetUntil = frame + (State.targetLock or 12)
    end
    return best
end

-- CFrames derivados do alvo, usados pelos hooks
local function hitCFrame()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    local dir = aimPosition - camPos
    if dir.Magnitude < 0.001 then return CFrame.new(aimPosition) end
    return CFrame.new(aimPosition, aimPosition + dir)
end

local function originCFrame()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    local dir = aimPosition - camPos
    if dir.Magnitude < 0.001 then return Workspace.CurrentCamera.CFrame end
    return CFrame.lookAt(camPos, aimPosition)
end

local function unitRay()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    local dir = aimPosition - camPos
    if dir.Magnitude < 0.001 then return Ray.new(camPos, Vector3.new(0,0,-1)) end
    return Ray.new(camPos, dir.Unit)
end

-- Devolve o HRP do jogador local quando ele existe, senão nil.
local function localHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

-- __index: mouse + HRP CFrame
local oldIndex
oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
    if State.silentAim and aimPosition then
        if self == mouse then
            if key == "Hit" then
                return hitCFrame()
            elseif key == "Target" then
                return target
            elseif key == "UnitRay" then
                return unitRay()
            elseif key == "Origin" then
                return originCFrame()
            end
        end

        -- Skill que lê hrp.CFrame.LookVector / .Position / etc.
        -- Intercepta só o HRP do jogador local. Leitura silenciosa: renderer
        -- do Roblox usa estado interno, não __index, então o boneco não gira.
        if key == "CFrame"
            and typeof(self) == "Instance"
            and self:IsA("BasePart")
            and self.Name == "HumanoidRootPart" then
            local hrp = localHRP()
            if hrp and self == hrp then
                return CFrame.lookAt(self.Position, aimPosition)
            end
        end
    end
    return oldIndex(self, key)
end))

-- __namecall: Camera:ScreenPointToRay / ViewportPointToRay
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    if not internalCall and State.silentAim and aimPosition then
        local method = getnamecallmethod()
        if (method == "ScreenPointToRay" or method == "ViewportPointToRay")
            and self == Workspace.CurrentCamera then
            return unitRay()
        end
    end
    return oldNamecall(self, ...)
end))

N.aim = {
    update = function()
        frame = frame + 1

        if State.silentAim then
            local t = pickTarget()
            if t and t.Parent then
                aimPosition = predictedPosition(t)
            else
                aimPosition = nil
            end
        else
            target      = nil
            aimPosition = nil
            targetUntil = 0
        end

        if frame % 120 == 0 then
            for k in pairs(visibilityCache) do
                if not k.Parent then visibilityCache[k] = nil end
            end
        end
    end,
    cleanup = function()
        if oldIndex then
            hookmetamethod(game, "__index", oldIndex)
            oldIndex = nil
        end
        if oldNamecall then
            hookmetamethod(game, "__namecall", oldNamecall)
            oldNamecall = nil
        end
        target        = nil
        aimPosition   = nil
        targetUntil   = 0
        visibilityCache = {}
    end,
}
