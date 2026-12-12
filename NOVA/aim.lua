-- NOVA/aim.lua — silent aim: raycast (guns), hitbox (M1), camera snap (skills),
-- aquisição, lock, prioridade, predição e NPCs (cache incremental).
local Players    = game:GetService("Players")
local Workspace  = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local setHook     = hookmetamethod
local getNamecall = getnamecallmethod

-- ─────────────────────────────────────────────────────────────
-- Estado
-- ─────────────────────────────────────────────────────────────
local target          = nil
local aimPosition     = nil
local hitCFrame       = CFrame.new()
local targetUntil     = 0
local nextAcquireAt   = 0
local frame           = 0
local internalCall    = false

local indexHooked     = false
local namecallHooked  = false
local indexTarget     = nil

local mouseTarget  = nil
local hookTarget   = nil
local hookCamera   = nil
local hookMaterial = nil
local unitRay      = nil
local originCFrame = nil
local aimDir       = nil
local aimNormal    = nil
local lookDir      = nil

local originPoints = {}
local originRadii  = {}
local originCount  = 0

local visibilityCache = {}

local slowFrames   = 0
local slowWindowAt = 0
local dtSum        = 0
local dtCount      = 0

local rayHits    = 0
local mouseHits  = 0
local hitboxHits = 0
local aimFrames  = 0

local cfgPart, cfgPriority, cfgTeam, cfgWall
local cfgFovCheck, cfgFovSize, cfgMaxDist

local function aimConfigChanged()
    return State.targetPart ~= cfgPart
        or State.aimPriority ~= cfgPriority
        or State.teamCheck ~= cfgTeam
        or State.wallCheck ~= cfgWall
        or State.fovCheck ~= cfgFovCheck
        or State.fovSize ~= cfgFovSize
        or State.maxDistance ~= cfgMaxDist
end

local function rememberAimConfig()
    cfgPart, cfgPriority = State.targetPart, State.aimPriority
    cfgTeam, cfgWall = State.teamCheck, State.wallCheck
    cfgFovCheck, cfgFovSize = State.fovCheck, State.fovSize
    cfgMaxDist = State.maxDistance
end

local IGNORE_ATTRS = { "Dead", "dead", "IsDead" }

local ACQUIRE_INTERVAL      = 0.05
local VISIBILITY_CACHE_TTL  = 0.15
local MAX_PREDICTION_OFFSET = 120

-- ─────────────────────────────────────────────────────────────
-- Utilidades
-- ─────────────────────────────────────────────────────────────
local rayParams, rayFilter
do
    local ok, params = pcall(RaycastParams.new)
    if ok and params then
        local okType, filterType = pcall(function() return Enum.RaycastFilterType.Exclude end)
        params.FilterType = okType and filterType or Enum.RaycastFilterType.Blacklist
        params.IgnoreWater = true
        rayParams = params
        rayFilter = {}
    end
end

local function getCamera()
    local camera = Workspace.CurrentCamera
    if camera and camera.Parent then return camera end
    return nil
end

local function isDeadCharacter(char)
    if not char or not char.Parent then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return true end
    for _, attr in ipairs(IGNORE_ATTRS) do
        if char:GetAttribute(attr) == true then return true end
    end
    return false
end

local function isTeammate(plr)
    if not State.teamCheck or not plr then return false end
    local myTeam = player.Team
    local otherTeam = plr.Team
    if myTeam == nil or otherTeam == nil then return false end
    return myTeam == otherTeam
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

local function isVisible(part, camera)
    if not State.wallCheck then return true end
    local now = os.clock()
    local cached = visibilityCache[part]
    if cached and (now - cached.ts) < VISIBILITY_CACHE_TTL then
        return cached.visible
    end

    camera = camera or getCamera()
    if not camera or not part.Parent or not rayParams then return false end

    local origin = camera.CFrame.Position
    local dir = part.Position - origin
    if dir.Magnitude < 1e-3 then return true end

    local count = 0
    if player.Character then
        count = count + 1
        rayFilter[count] = player.Character
    end
    count = count + 1
    rayFilter[count] = part.Parent
    for i = count + 1, #rayFilter do rayFilter[i] = nil end
    rayParams.FilterDescendantsInstances = rayFilter

    internalCall = true
    local okCall, hit = pcall(function()
        return Workspace:Raycast(origin, dir, rayParams)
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

-- ─────────────────────────────────────────────────────────────
-- Avaliação de candidatos
-- ─────────────────────────────────────────────────────────────
local function evaluateCandidate(part, camera, center, ignoreFov)
    local char = part and part.Parent
    if not char then return nil end
    if isDeadCharacter(char) then return nil end

    local owner = Players:GetPlayerFromCharacter(char)
    if owner and isTeammate(owner) then return nil end

    local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
    if not onScreen or screenPos.Z <= 0 then return nil end
    local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude

    local fov = tonumber(State.fovSize) or 0
    if not ignoreFov and State.fovCheck ~= false and fov > 0 and screenDist > fov then
        return nil
    end

    local worldDist = (camera.CFrame.Position - part.Position).Magnitude
    local maxDist = tonumber(State.maxDistance) or 0
    if maxDist > 0 and worldDist > maxDist then return nil end

    if not isVisible(part, camera) then return nil end

    if State.aimPriority == "Distance" then
        return worldDist
    elseif State.aimPriority == "Health" then
        local hum = char:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or math.huge
    end
    return screenDist
end

-- ─────────────────────────────────────────────────────────────
-- Cache incremental de NPCs (evita scan de Workspace a cada 1s)
-- ─────────────────────────────────────────────────────────────
local MAX_NPC_CANDIDATES = 100

local npcSet, npcList = {}, {}
local npcConnected    = false
local npcPruneAt      = 0

local function isNpcModel(model)
    if not model or not model:IsA("Model") then return false end
    if model == player.Character then return false end
    if not model:FindFirstChildOfClass("Humanoid") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    return true
end

local function addNpc(model)
    if npcSet[model] then return end
    if #npcList >= MAX_NPC_CANDIDATES then return end
    if not isNpcModel(model) then return end
    npcSet[model] = true
    npcList[#npcList + 1] = model
end

local function removeNpc(model)
    if not npcSet[model] then return end
    npcSet[model] = nil
    for i = #npcList, 1, -1 do
        if npcList[i] == model then
            table.remove(npcList, i)
            break
        end
    end
end

local function bootstrapNpcs()
    local kids = Workspace:GetChildren()
    for i = 1, #kids do
        if #npcList >= MAX_NPC_CANDIDATES then return end
        addNpc(kids[i])
    end
end

local function connectNpcWatcher()
    if npcConnected then return end
    npcConnected = true

    local function track(conn)
        if N.track then return N.track(conn) end
        return conn
    end

    track(Workspace.ChildAdded:Connect(function(child)
        if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
            addNpc(child)
        end
    end))

    track(Workspace.ChildRemoved:Connect(function(child)
        removeNpc(child)
    end))
end

local function refreshNpcs()
    if not npcConnected then
        bootstrapNpcs()
        connectNpcWatcher()
    end

    local now = os.clock()
    if now - npcPruneAt >= 1 then
        npcPruneAt = now
        for i = #npcList, 1, -1 do
            if not npcList[i].Parent then
                removeNpc(npcList[i])
            end
        end
    end

    return npcList
end

-- ─────────────────────────────────────────────────────────────
-- Aquisição de alvo
-- ─────────────────────────────────────────────────────────────
local function pickTarget(camera)
    if not camera then return nil end
    local center = camera.ViewportSize * 0.5
    local now = os.clock()

    if target and target.Parent and targetUntil >= frame then
        local desired = getAimPart(target.Parent)
        if desired == target and evaluateCandidate(target, camera, center, true) then
            return target
        end
        target, targetUntil = nil, 0
    end

    if now < nextAcquireAt then
        if target and target.Parent then return target end
        return nil
    end
    nextAcquireAt = now + ACQUIRE_INTERVAL

    local best, bestScore

    local players = Players:GetPlayers()
    for i = 1, #players do
        local plr = players[i]
        if plr ~= player and not isTeammate(plr) then
            local char = plr.Character
            if char and not isDeadCharacter(char) then
                local part = getAimPart(char)
                if part then
                    local score = evaluateCandidate(part, camera, center, false)
                    if score and (not bestScore or score < bestScore) then
                        best, bestScore = part, score
                    end
                end
            end
        end
    end

    if State.targetNpcs then
        local npcs = refreshNpcs()
        local n = #npcs
        if n > 0 then
            local camPos = camera.CFrame.Position
            local maxDist = tonumber(State.maxDistance) or 0
            local hardCap = maxDist > 0 and maxDist or 2000

            local candidates, candidateCount = {}, 0
            for i = 1, n do
                local model = npcs[i]
                if model.Parent then
                    local root = model:FindFirstChild("HumanoidRootPart")
                        or model:FindFirstChild("Head")
                    if root then
                        local d = (root.Position - camPos).Magnitude
                        if d <= hardCap then
                            candidateCount = candidateCount + 1
                            candidates[candidateCount] = { model = model, dist = d }
                        end
                    end
                end
            end

            if candidateCount > 0 then
                table.sort(candidates, function(a, b) return a.dist < b.dist end)
                local evalLimit = math.min(candidateCount, 25)
                for i = 1, evalLimit do
                    local model = candidates[i].model
                    if not isDeadCharacter(model) then
                        local part = getAimPart(model)
                        if part then
                            local score = evaluateCandidate(part, camera, center, false)
                            if score and (not bestScore or score < bestScore) then
                                best, bestScore = part, score
                            end
                        end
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

-- ─────────────────────────────────────────────────────────────
-- Origens do jogador (câmera + cabeça + HRP + Handle da tool)
-- ─────────────────────────────────────────────────────────────
local function addOrigin(pos, radius)
    if pos then
        originCount = originCount + 1
        originPoints[originCount] = pos
        originRadii[originCount] = radius
    end
end

local function collectOriginPoints(char)
    originCount = 0
    if originCFrame then addOrigin(originCFrame.Position, 18) end
    if char then
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then addOrigin(head.Position, 12) end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then addOrigin(root.Position, 12) end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then
                addOrigin(handle.Position, 15)
            end
        end
    end
end

local function isAimAligned(origin, direction)
    if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
        return false
    end
    local dirMag = direction.Magnitude
    if dirMag < 1e-3 then return false end

    local nearPlayer = false
    for i = 1, originCount do
        if (origin - originPoints[i]).Magnitude <= originRadii[i] then
            nearPlayer = true
            break
        end
    end
    if not nearPlayer then return false end

    if lookDir then
        return (direction / dirMag):Dot(lookDir) > 0.5
    end
    return true
end

-- ─────────────────────────────────────────────────────────────
-- Hitbox silent aim (M1 / melee)
-- ─────────────────────────────────────────────────────────────
local function mergeResults(a, b)
    if type(b) ~= "table" or #b == 0 then return a end
    if type(a) ~= "table" then return b end
    local seen, out = {}, {}
    for i = 1, #a do seen[a[i]] = true; out[i] = a[i] end
    for i = 1, #b do
        if not seen[b[i]] then out[#out + 1] = b[i] end
    end
    return out
end

local function isNearPlayerOrigin(pos)
    if not originCFrame then return false end
    return (pos - originCFrame.Position).Magnitude <= 25
end

local function expandedBoxFor(cf, size)
    local a = cf.Position - size * 0.5
    local b = aimPosition - size * 0.5
    local minPos = Vector3.new(math.min(a.X,b.X), math.min(a.Y,b.Y), math.min(a.Z,b.Z))
    local maxPos = Vector3.new(math.max(a.X,b.X), math.max(a.Y,b.Y), math.max(a.Z,b.Z))
    local mid = (minPos + maxPos) * 0.5
    local newSize = (maxPos - minPos) + Vector3.new(2, 2, 2)
    return CFrame.new(mid), newSize
end

-- ─────────────────────────────────────────────────────────────
-- Hooks
-- ─────────────────────────────────────────────────────────────
local oldIndex, oldNamecall

local function onIndex(self, key)
    if self ~= mouse or not State.silentAim or not aimPosition then
        return oldIndex(self, key)
    end
    if key == "Hit" then
        mouseHits = mouseHits + 1
        return hitCFrame
    elseif key == "Target" then
        mouseHits = mouseHits + 1
        return mouseTarget
    elseif key == "UnitRay" then
        mouseHits = mouseHits + 1
        if unitRay then return unitRay end
    elseif key == "Origin" then
        if originCFrame then return originCFrame end
    end
    return oldIndex(self, key)
end

local function onNamecall(self, ...)
    if not State.silentAim or not aimPosition or internalCall then
        return oldNamecall(self, ...)
    end

    local method = getNamecall and getNamecall()

    if method == "ScreenPointToRay" or method == "ViewportPointToRay" then
        if self == hookCamera and unitRay then
            rayHits = rayHits + 1
            return unitRay
        end

    elseif method == "Raycast" then
        if self == Workspace and aimDir then
            local origin, direction, params = ...
            if isAimAligned(origin, direction) then
                local toTarget = aimPosition - origin
                if toTarget.Magnitude > 1e-3 then
                    rayHits = rayHits + 1
                    return oldNamecall(self, origin, toTarget, params)
                end
            end
        end

    elseif method == "FindPartOnRay"
        or method == "FindPartOnRayWithIgnoreList"
        or method == "FindPartOnRayWithWhitelist" then
        if self == Workspace then
            local ray = ...
            if ray and isAimAligned(ray.Origin, ray.Direction) then
                rayHits = rayHits + 1
                return hookTarget, aimPosition, aimNormal, hookMaterial
            end
        end

    elseif method == "GetPartBoundsInBox" then
        if self ~= Workspace or not State.hitboxAim then
            return oldNamecall(self, ...)
        end
        local cf, size, params = ...
        if not isNearPlayerOrigin(cf.Position) then
            return oldNamecall(self, ...)
        end

        internalCall = true
        local ok1, result = pcall(oldNamecall, self, cf, size, params)
        internalCall = false
        if not ok1 or type(result) ~= "table" then
            return oldNamecall(self, ...)
        end

        local newCF, newSize = expandedBoxFor(cf, size)
        internalCall = true
        local ok2, result2 = pcall(function()
            return Workspace:GetPartBoundsInBox(newCF, newSize, params)
        end)
        internalCall = false

        if ok2 and type(result2) == "table" and #result2 > 0 then
            hitboxHits = hitboxHits + 1
            return mergeResults(result, result2)
        end
        return result

    elseif method == "GetPartBoundsInRadius" then
        if self ~= Workspace or not State.hitboxAim then
            return oldNamecall(self, ...)
        end
        local pos, radius, params = ...
        if not isNearPlayerOrigin(pos) then
            return oldNamecall(self, ...)
        end

        internalCall = true
        local ok1, result = pcall(oldNamecall, self, pos, radius, params)
        internalCall = false
        if not ok1 or type(result) ~= "table" then
            return oldNamecall(self, ...)
        end

        local dist = (aimPosition - pos).Magnitude
        if dist <= radius + 1 then return result end
        local newRadius = dist + 2

        internalCall = true
        local ok2, result2 = pcall(function()
            return Workspace:GetPartBoundsInRadius(pos, newRadius, params)
        end)
        internalCall = false

        if ok2 and type(result2) == "table" and #result2 > 0 then
            hitboxHits = hitboxHits + 1
            return mergeResults(result, result2)
        end
        return result

    elseif method == "GetPartsInPart" then
        if self ~= Workspace or not State.hitboxAim then
            return oldNamecall(self, ...)
        end
        local part, params = ...
        if not part or not part:IsA("BasePart") then
            return oldNamecall(self, ...)
        end
        if not isNearPlayerOrigin(part.Position) then
            return oldNamecall(self, ...)
        end

        internalCall = true
        local ok1, result = pcall(oldNamecall, self, part, params)
        internalCall = false
        if not ok1 or type(result) ~= "table" then
            return oldNamecall(self, ...)
        end

        local a = part.Position - part.Size * 0.5
        local b = aimPosition - part.Size * 0.5
        local minPos = Vector3.new(math.min(a.X,b.X), math.min(a.Y,b.Y), math.min(a.Z,b.Z))
        local maxPos = Vector3.new(math.max(a.X,b.X), math.max(a.Y,b.Y), math.max(a.Z,b.Z))
        local mid = (minPos + maxPos) * 0.5
        local newSize = (maxPos - minPos) + Vector3.new(2, 2, 2)

        internalCall = true
        local ok2, result2 = pcall(function()
            return Workspace:GetPartBoundsInBox(CFrame.new(mid), newSize, params)
        end)
        internalCall = false

        if ok2 and type(result2) == "table" and #result2 > 0 then
            hitboxHits = hitboxHits + 1
            return mergeResults(result, result2)
        end
        return result
    end

    return oldNamecall(self, ...)
end

-- ─────────────────────────────────────────────────────────────
-- Instalação / remoção dos hooks
-- ─────────────────────────────────────────────────────────────
local function hookFailed(reason)
    if not N.warnedHook then
        N.warnedHook = true
        warn("[NOVA] mouse hook inativo: " .. tostring(reason))
    end
end

local function warnRay(reason)
    if not N.warnedRayHook then
        N.warnedRayHook = true
        warn("[NOVA] ray hook inativo: " .. tostring(reason))
    end
end

local function installIndexHook()
    if indexHooked then return true end
    if type(setHook) ~= "function" then
        return false, "hookmetamethod indisponivel neste executor"
    end

    local candidates = { game }
    if mouse then candidates[#candidates + 1] = mouse end

    for _, object in ipairs(candidates) do
        local ok, old = pcall(setHook, object, "__index", onIndex)
        if ok and type(old) == "function" then
            oldIndex = old
            indexTarget = object
            indexHooked = true
            return true
        end
    end
    return false, "hook __index indisponivel"
end

local function installNamecallHook()
    if namecallHooked then return true end
    if type(setHook) ~= "function" then
        return false, "hookmetamethod indisponivel neste executor"
    end
    local ok, old = pcall(setHook, game, "__namecall", onNamecall)
    if ok and type(old) == "function" then
        oldNamecall = old
        namecallHooked = true
        return true
    end
    return false, "hook __namecall indisponivel"
end

local function releaseNamecallHook()
    if not namecallHooked then return end
    namecallHooked = false
    if oldNamecall and type(setHook) == "function" then
        pcall(setHook, game, "__namecall", oldNamecall)
    end
    oldNamecall = nil
end

local function releaseIndexHook()
    if not indexHooked then return end
    indexHooked = false
    if oldIndex and indexTarget and type(setHook) == "function" then
        pcall(setHook, indexTarget, "__index", oldIndex)
    end
    oldIndex, indexTarget = nil, nil
end

local function releaseHooks()
    releaseNamecallHook()
    releaseIndexHook()
end

local function syncHooks()
    if State.silentAim and not namecallHooked and not N.namecallBroken then
        local okNc, ncErr = installNamecallHook()
        if not okNc then
            N.namecallBroken = true
            warnRay(ncErr)
        end
    end

    if State.silentAim and State.aimMouseHook then
        if not indexHooked and not N.indexBroken then
            local okIdx, idxErr = installIndexHook()
            if not okIdx then
                N.indexBroken = true
                hookFailed(idxErr)
            end
        end
    elseif indexHooked then
        releaseIndexHook()
    end
end

-- ─────────────────────────────────────────────────────────────
-- Update
-- ─────────────────────────────────────────────────────────────
local function clearAim()
    aimPosition, mouseTarget, hookTarget = nil, nil, nil
    unitRay, originCFrame, aimDir, aimNormal, lookDir = nil, nil, nil, nil, nil
    hookCamera, hookMaterial = nil, nil
    originCount = 0
end

N.aim = N.aim or {}

N.aim.getStats = function()
    return {
        rayHits    = rayHits,
        mouseHits  = mouseHits,
        hitboxHits = hitboxHits,
        aimFrames  = aimFrames,
        indexHook  = indexHooked,
        namecall   = namecallHooked,
        target     = target and target.Name or nil,
    }
end

N.aim.getSnapshot = function()
    if not aimPosition or not aimDir or not target or not target.Parent then return nil end
    return { position = aimPosition, dir = aimDir, target = target }
end

N.aim.resetHooks = function()
    releaseHooks()
    N.namecallBroken = nil
    N.indexBroken = nil
    N.warnedNoRay = nil
end

-- ─────────────────────────────────────────────────────────────
-- Camera snap (skills de fruta)
-- ─────────────────────────────────────────────────────────────
local SKILL_KEYS = {
    [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true,
    [Enum.KeyCode.C] = true, [Enum.KeyCode.V] = true,
    [Enum.KeyCode.F] = true, [Enum.KeyCode.E] = true,
}
local snapHeld = false
local snapConns = {}

local function bindSnapInputs()
    if #snapConns > 0 then return end
    snapConns[#snapConns+1] = UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or SKILL_KEYS[input.KeyCode] then
            snapHeld = true
        end
    end)
    snapConns[#snapConns+1] = UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or SKILL_KEYS[input.KeyCode] then
            snapHeld = false
        end
    end)
end

local function cameraSnapStep(dt)
    if not State.cameraSnap or not State.silentAim then return end
    if not snapHeld then return end
    local snap = N.aim.getSnapshot and N.aim.getSnapshot()
    if not snap then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local goal = CFrame.lookAt(cam.CFrame.Position, snap.position)
    local alpha = math.clamp((tonumber(State.snapStrength) or 60) / 100 * dt * 20, 0, 1)
    cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end

bindSnapInputs()
RunService:BindToRenderStep("NOVA_CamSnap",
    Enum.RenderPriority.Camera.Value + 1, cameraSnapStep)

N.aim.update = function(dt)
    frame = frame + 1

    if not State.silentAim then
        if indexHooked or namecallHooked then releaseHooks() end
        target, targetUntil = nil, 0
        clearAim()
        slowFrames, dtSum, dtCount = 0, 0, 0
        slowWindowAt = os.clock()
        rayHits, aimFrames, mouseHits, hitboxHits = 0, 0, 0, 0
        return
    end

    syncHooks()

    if aimConfigChanged() then
        target, targetUntil = nil, 0
        nextAcquireAt = 0
        rememberAimConfig()
    end

    local camera = getCamera()
    local picked = pickTarget(camera)
    local predicted = picked and predictedPosition(picked)

    if picked and predicted and camera then
        target = picked
        aimPosition = predicted
        mouseTarget, hookTarget = picked, picked
        hookMaterial = picked.Material
        hookCamera = camera
        originCFrame = camera.CFrame
        lookDir = originCFrame.LookVector

        local delta = predicted - originCFrame.Position
        local dist = delta.Magnitude
        if dist > 1e-3 then
            aimDir = delta / dist
            aimNormal = aimDir * -1
            unitRay = Ray.new(originCFrame.Position, aimDir)
            hitCFrame = CFrame.lookAt(predicted, predicted + aimDir)
        else
            aimDir, aimNormal, unitRay = nil, nil, nil
            hitCFrame = CFrame.new(predicted)
        end

        collectOriginPoints(player.Character)

        aimFrames = aimFrames + 1
        if not State.aimMouseHook
            and not N.warnedNoRay
            and aimFrames > 240
            and rayHits == 0 and mouseHits == 0 and hitboxHits == 0 then
            N.warnedNoRay = true
            warn("[NOVA] Nenhum hook de mira interceptado em ~4s.\n"
                .. "  - Guns:     ative 'Mouse Hook (heavy)'.\n"
                .. "  - M1/melee: confirme 'Hitbox Aim' ligado.\n"
                .. "  - Skills:   use 'Camera Snap'.\n"
                .. "Veja o card DIAGNOSTICS na aba AIM.")
        end
    else
        target, targetUntil = nil, 0
        clearAim()
        aimFrames = 0
    end

    if indexHooked or namecallHooked then
        if dt then
            local now = os.clock()
            if now - slowWindowAt > 8 then
                slowFrames, slowWindowAt = 0, now
            end
            if dt > 1.0 then
                slowFrames = slowFrames + 3
            elseif dt > 0.35 then
                slowFrames = slowFrames + 1
            end
            dtSum = dtSum + dt
            dtCount = dtCount + 1
        end

        local stalled = slowFrames >= 3
        local avgSlow = false
        if dtCount >= 30 then
            avgSlow = (dtSum / dtCount) > 0.2
            dtSum, dtCount = 0, 0
        end

        if stalled or (avgSlow and indexHooked) then
            slowFrames, dtSum, dtCount = 0, 0, 0
            slowWindowAt = os.clock()
            if indexHooked then
                releaseIndexHook()
                State.aimMouseHook = false
                warn("[NOVA] Mouse Hook desativado automaticamente: __index global pesa demais. Silent aim segue via raycast.")
            else
                releaseHooks()
                State.silentAim = false
                target, aimPosition = nil, nil
                clearAim()
                warn("[NOVA] Silent Aim desativado: travamento detectado neste executor.")
            end
            if N.render and N.currentCategory then
                pcall(N.render, N.currentCategory)
            end
        end
    else
        slowFrames, dtSum, dtCount = 0, 0, 0
    end

    if frame % 120 == 0 then
        for part in pairs(visibilityCache) do
            if not part.Parent then
                visibilityCache[part] = nil
            end
        end
    end

    if frame % 60 == 0 and N.aimStatsLabel and N.aimStatsLabel.Parent then
        local t = N.aim.getStats()
        N.aimStatsLabel.Text = string.format(
            "Ray %d | Mouse %d | Hitbox %d | Frames %d | %s",
            t.rayHits, t.mouseHits, t.hitboxHits, t.aimFrames, t.target or "-"
        )
    end
end

N.aim.cleanup = function()
    releaseHooks()
    target, aimPosition = nil, nil
    targetUntil = 0
    nextAcquireAt = 0
    clearAim()
    slowFrames, slowWindowAt, dtSum, dtCount = 0, 0, 0, 0
    rayHits, aimFrames, mouseHits, hitboxHits = 0, 0, 0, 0
    visibilityCache = {}
    pingCache, pingCacheAt = 0, -1e9
    npcSet, npcList = {}, {}
    npcConnected = false
    npcPruneAt = 0

    pcall(function()
        RunService:UnbindFromRenderStep("NOVA_CamSnap")
    end)
    for _, c in ipairs(snapConns) do pcall(function() c:Disconnect() end) end
    snapConns = {}
end