-- NOVA/aim.lua — silent aim com target lock, prioridade, predição e NPCs
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local wrap        = newcclosure or function(f) return f end
local setHook     = hookmetamethod
local getNamecall = getnamecallmethod

local target          = nil
local aimPosition     = nil
local hitCFrame       = CFrame.new()
local targetUntil     = 0
local frame           = 0
local internalCall    = false
local hooksInstalled  = false
local visibilityCache = {}
local npcCache        = {}
local npcCacheAt      = 0

local IGNORE_ATTRS = { "Dead", "dead", "IsDead" }

local function isDeadCharacter(char)
    if not char or not char.Parent then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return true end
    for _, attr in ipairs(IGNORE_ATTRS) do
        if char:GetAttribute(attr) == true then return true end
    end
    return false
end

local function isValidPart(p)
    return p ~= nil and p:IsA("BasePart") and p.Transparency <= 0.95
end

local function getAimPart(char)
    if not char then return nil end
    local wanted = State.targetPart or "Head"

    local p = char:FindFirstChild(wanted)
    if isValidPart(p) then return p end

    if wanted == "UpperTorso" then
        p = char:FindFirstChild("Torso")
        if isValidPart(p) then return p end
    elseif wanted == "Torso" then
        p = char:FindFirstChild("UpperTorso")
        if isValidPart(p) then return p end
    end

    p = char:FindFirstChild("HumanoidRootPart")
    if isValidPart(p) then return p end

    p = char:FindFirstChild("Head")
    if isValidPart(p) then return p end

    return nil
end

local function isVisible(part)
    if not State.wallCheck then return true end
    local now = os.clock()
    local cached = visibilityCache[part]
    if cached and (now - cached.ts) < 0.08 then
        return cached.visible
    end

    local camera = Workspace.CurrentCamera
    if not camera or not part.Parent then return false end

    local origin = camera.CFrame.Position
    local dir = part.Position - origin
    if dir.Magnitude < 1e-3 then return true end

    local params = RaycastParams.new()
    local ok, ftype = pcall(function() return Enum.RaycastFilterType.Exclude end)
    params.FilterType = ok and ftype or Enum.RaycastFilterType.Blacklist
    params.IgnoreWater = true

    local filter = {}
    if player.Character then filter[#filter + 1] = player.Character end
    filter[#filter + 1] = part.Parent
    params.FilterDescendantsInstances = filter

    internalCall = true
    local okCall, hit = pcall(function()
        return Workspace:Raycast(origin, dir, params)
    end)
    internalCall = false
    if not okCall then return true end

    local visible = hit == nil
        or (hit.Instance ~= nil and hit.Instance:IsDescendantOf(part.Parent))

    visibilityCache[part] = { ts = now, visible = visible }
    return visible
end

local pingCache, pingCacheAt = 0, -1e9

local function getPingSeconds()
    local now = os.clock()
    if now - pingCacheAt < 1 then return pingCache end
    pingCacheAt = now
    pingCache = 0
    local ok, value = pcall(function()
        local stats = game:GetService("Stats")
        return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(value) == "number" and value > 0 then
        pingCache = math.clamp(value / 1000, 0, 0.25)
    end
    return pingCache
end

local function readVelocity(part)
    local ok, vel = pcall(function() return part.AssemblyLinearVelocity end)
    if ok and typeof(vel) == "Vector3" then return vel end
    ok, vel = pcall(function() return part.Velocity end)
    if ok and typeof(vel) == "Vector3" then return vel end
    return nil
end

local MAX_PREDICTION_OFFSET = 120

local function predictedPosition(part)
    if not part then return nil end
    local okPos, base = pcall(function() return part.Position end)
    if not okPos or typeof(base) ~= "Vector3" then return nil end
    if not State.predictive then return base end

    local vel = readVelocity(part)
    if not vel then return base end

    local lead = math.clamp((tonumber(State.predictionTime) or 100) / 1000, 0, 0.5)
    if lead <= 0 then return base end
    lead = lead + getPingSeconds()

    local offset = vel * lead
    if offset.Magnitude < 1e-3 then return base end
    if offset.Magnitude > MAX_PREDICTION_OFFSET then
        offset = offset.Unit * MAX_PREDICTION_OFFSET
    end
    return base + offset
end

local function scoreCandidate(part, center, camera, ignoreFov)
    local char = part and part.Parent
    if not char then return nil end
    if isDeadCharacter(char) then return nil end

    local pos, onScreen = camera:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then return nil end

    local screenDist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
    if not ignoreFov and screenDist > State.fovSize then return nil end

    local worldDist = (camera.CFrame.Position - part.Position).Magnitude
    if State.maxDistance and State.maxDistance > 0 and worldDist > State.maxDistance then
        return nil
    end

    if not isVisible(part) then return nil end

    if State.aimPriority == "Distance" then
        return worldDist
    elseif State.aimPriority == "Health" then
        local hum = char:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or 9999
    end
    return screenDist
end

local function refreshNpcs()
    local now = os.clock()
    if now - npcCacheAt < 1 then return npcCache end
    npcCacheAt = now
    npcCache = {}

    local seen = {}
    local function scan(container)
        if not container then return end
        for _, model in ipairs(container:GetChildren()) do
            if not seen[model]
                and model:IsA("Model")
                and model ~= player.Character
                and model:FindFirstChildOfClass("Humanoid")
                and not Players:GetPlayerFromCharacter(model) then
                seen[model] = true
                npcCache[#npcCache + 1] = model
            end
        end
    end

    scan(Workspace)
    for _, folderName in ipairs({ "Enemies", "Mobs", "NPCs", "Monsters" }) do
        scan(Workspace:FindFirstChild(folderName))
    end

    return npcCache
end

local function candidatePart(plr)
    if plr == player then return nil end
    local char = plr.Character
    if not char or isDeadCharacter(char) then return nil end
    if State.teamCheck and plr.Team ~= nil and plr.Team == player.Team then
        return nil
    end
    return getAimPart(char)
end

local function pickTarget()
    local camera = Workspace.CurrentCamera
    if not camera then return nil end
    local center = camera.ViewportSize * 0.5

    if target and target.Parent and targetUntil > frame then
        if scoreCandidate(target, center, camera, true) then
            return target
        end
        target, targetUntil = nil, 0
    end

    local best, bestScore = nil, math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        local part = candidatePart(plr)
        if part then
            local score = scoreCandidate(part, center, camera)
            if score and score < bestScore then
                best, bestScore = part, score
            end
        end
    end

    if State.targetNpcs then
        for _, model in ipairs(refreshNpcs()) do
            if model.Parent and not isDeadCharacter(model) then
                local part = getAimPart(model)
                if part then
                    local score = scoreCandidate(part, center, camera)
                    if score and score < bestScore then
                        best, bestScore = part, score
                    end
                end
            end
        end
    end

    if best then
        target = best
        targetUntil = frame + (tonumber(State.targetLock) or 0)
    end
    return best
end

local oldIndex, oldNamecall

local function onIndex(self, key)
    if self ~= mouse or not State.silentAim or not aimPosition then
        return oldIndex(self, key)
    end
    if key == "Hit" then
        return hitCFrame
    elseif key == "Target" then
        return target
    elseif key == "UnitRay" then
        local camera = Workspace.CurrentCamera
        if camera then
            local dir = aimPosition - camera.CFrame.Position
            if dir.Magnitude > 1e-3 then
                return Ray.new(camera.CFrame.Position, dir.Unit)
            end
        end
    elseif key == "Origin" then
        local camera = Workspace.CurrentCamera
        if camera then return camera.CFrame end
    end
    return oldIndex(self, key)
end

local function onNamecall(self, ...)
    local method = getNamecall and getNamecall()
    if method and not internalCall and State.silentAim and aimPosition then
        if (method == "ScreenPointToRay" or method == "ViewportPointToRay")
            and self == Workspace.CurrentCamera then
            local origin = self.CFrame.Position
            local dir = aimPosition - origin
            if dir.Magnitude > 1e-3 then
                return Ray.new(origin, dir.Unit)
            end
        elseif self == Workspace and (method == "FindPartOnRay"
            or method == "FindPartOnRayWithIgnoreList"
            or method == "FindPartOnRayWithWhitelist") then
            if target and target.Parent then
                return target, aimPosition, Vector3.new(), target.Material
            end
        end
    end
    return oldNamecall(self, ...)
end

local function hookFailed(reason)
    if not N.warnedHook then
        N.warnedHook = true
        warn("[NOVA] silent aim inativo: " .. tostring(reason))
    end
end

local function installHooks()
    if hooksInstalled or N.hookBroken then return end
    if type(setHook) ~= "function" then
        N.hookBroken = true
        return hookFailed("hookmetamethod indisponivel neste executor")
    end

    local okIdx, idx = pcall(setHook, game, "__index", wrap(onIndex))
    if not okIdx then
        N.hookBroken = true
        return hookFailed(idx)
    end
    oldIndex = idx

    local okNc, nc = pcall(setHook, game, "__namecall", wrap(onNamecall))
    if not okNc then
        pcall(setHook, game, "__index", oldIndex)
        oldIndex = nil
        N.hookBroken = true
        return hookFailed(nc)
    end
    oldNamecall = nc

    hooksInstalled = true
end

local function releaseHooks()
    if not hooksInstalled then return end
    hooksInstalled = false
    if oldIndex and type(setHook) == "function" then
        pcall(setHook, game, "__index", oldIndex)
    end
    if oldNamecall and type(setHook) == "function" then
        pcall(setHook, game, "__namecall", oldNamecall)
    end
    oldIndex, oldNamecall = nil, nil
end

N.aim = {
    update = function()
        frame = frame + 1

        if State.silentAim then
            installHooks()
            local t = pickTarget()
            if t and t.Parent then
                local predicted = predictedPosition(t)
                if predicted then
                    aimPosition = predicted
                    hitCFrame = CFrame.new(aimPosition)
                else
                    target, aimPosition, targetUntil = nil, nil, 0
                end
            else
                target, aimPosition, targetUntil = nil, nil, 0
            end
        else
            target, aimPosition, targetUntil = nil, nil, 0
        end

        if frame % 120 == 0 then
            for part in pairs(visibilityCache) do
                if not part.Parent then
                    visibilityCache[part] = nil
                end
            end
        end
    end,

    cleanup = function()
        releaseHooks()
        target, aimPosition = nil, nil
        targetUntil = 0
        visibilityCache = {}
        npcCache = {}
        npcCacheAt = 0
        pingCache, pingCacheAt = 0, -1e9
    end,
}
