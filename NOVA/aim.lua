-- NOVA/aim.lua — silent aim com target lock, prioridade, predição e NPCs
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local setHook     = hookmetamethod
local getNamecall = getnamecallmethod
local checkcaller = checkcaller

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
local visibilityCache = {}
local npcCache        = {}
local npcCacheAt      = 0
local slowFrames      = 0
local slowWindowAt    = 0
local dtSum           = 0
local dtCount         = 0

local IGNORE_ATTRS = { "Dead", "dead", "IsDead" }

-- RaycastParams reaproveitado (evita alocar um objeto por verificação).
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

local VISIBILITY_CACHE_TTL = 0.15

local function isVisible(part)
    if not State.wallCheck then return true end
    local now = os.clock()
    local cached = visibilityCache[part]
    if cached and (now - cached.ts) < VISIBILITY_CACHE_TTL then
        return cached.visible
    end

    local camera = Workspace.CurrentCamera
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

local MAX_NPC_CANDIDATES = 100

local function refreshNpcs()
    local now = os.clock()
    if now - npcCacheAt < 1 then return npcCache end
    npcCacheAt = now
    npcCache = {}

    local seen = {}
    local function scan(container)
        if not container then return end
        for _, model in ipairs(container:GetChildren()) do
            if #npcCache >= MAX_NPC_CANDIDATES then return end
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

    -- Aquisição de alvo no máximo a cada 50 ms; o alvo já travado continua
    -- sendo validado e a predição é atualizada em todo frame.
    local now = os.clock()
    if now < nextAcquireAt then return nil end
    nextAcquireAt = now + 0.05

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

-- Valores pré-calculados no update. O hook só devolve campos prontos: nenhuma
-- leitura de propriedade nem Raycast é feita dentro dele (isso é o que
-- travava o jogo no celular).
local mouseTarget  = nil
local unitRay      = nil
local originCFrame = nil
local hookCamera   = nil
local hookTarget   = nil

local function onIndex(self, key)
    if self ~= mouse or not State.silentAim or not aimPosition then
        return oldIndex(self, key)
    end
    if checkcaller and checkcaller() then
        return oldIndex(self, key)
    end
    if key == "Hit" then
        return hitCFrame
    elseif key == "Target" then
        return mouseTarget
    elseif key == "UnitRay" then
        if unitRay then return unitRay end
    elseif key == "Origin" then
        if originCFrame then return originCFrame end
    end
    return oldIndex(self, key)
end

local function onNamecall(self, ...)
    -- Saída rápida: com silent aim desligado/sem alvo o hook não faz nada.
    if not State.silentAim or not aimPosition or internalCall then
        return oldNamecall(self, ...)
    end
    if checkcaller and checkcaller() then
        return oldNamecall(self, ...)
    end

    local method = getNamecall and getNamecall()
    if method == "ScreenPointToRay" or method == "ViewportPointToRay" then
        if self == hookCamera and unitRay then return unitRay end
    elseif self == Workspace and (method == "FindPartOnRay"
        or method == "FindPartOnRayWithIgnoreList"
        or method == "FindPartOnRayWithWhitelist") then
        if hookTarget and hookTarget.Parent then
            return hookTarget, aimPosition, Vector3.new(), hookTarget.Material
        end
    end
    return oldNamecall(self, ...)
end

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

-- __index dispara em TODA leitura de propriedade de QUALQUER instância do
-- jogo (a metatable é compartilhada), então é o hook mais caro. Ele é
-- opcional: só entra se o jogo usar mouse.Hit/UnitRay.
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
    -- Hook leve (raycast/FindPartOnRay/ScreenPointToRay): sempre ligado
    -- enquanto o silent aim estiver ativo.
    if State.silentAim and not namecallHooked and not N.namecallBroken then
        local okNc, ncErr = installNamecallHook()
        if not okNc then
            N.namecallBroken = true
            warnRay(ncErr)
        end
    end

    -- Hook pesado (mouse.Hit/Target/UnitRay): apenas sob demanda.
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

N.aim = {
    update = function(dt)
        frame = frame + 1

        if State.silentAim then
            syncHooks()
            local t = pickTarget()
            if t and t.Parent then
                local predicted = predictedPosition(t)
                if predicted then
                    local camera = Workspace.CurrentCamera
                    aimPosition = predicted
                    hitCFrame = CFrame.new(predicted)
                    mouseTarget = t
                    hookTarget = t
                    hookCamera = camera
                    if camera then
                        originCFrame = camera.CFrame
                        local dir = predicted - originCFrame.Position
                        if dir.Magnitude > 1e-3 then
                            unitRay = Ray.new(originCFrame.Position, dir.Unit)
                        else
                            unitRay = nil
                        end
                    else
                        originCFrame, unitRay = nil, nil
                    end
                else
                    target, aimPosition, targetUntil = nil, nil, 0
                    mouseTarget, hookTarget = nil, nil
                end
            else
                target, aimPosition, targetUntil = nil, nil, 0
                mouseTarget, hookTarget = nil, nil
            end

            -- Guarda de FPS: se o hook pesado derrubar o jogo, remove só ele e
            -- mantém o modo raycast. Se nem isso, desliga o silent aim.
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

                -- FPS médio baixo só condena o hook pesado; o modo leve só cai
                -- em travamento real (frame de 1s+).
                if stalled or (avgSlow and indexHooked) then
                    slowFrames, dtSum, dtCount = 0, 0, 0
                    slowWindowAt = os.clock()
                    if indexHooked then
                        releaseIndexHook()
                        State.aimMouseHook = false
                        warn("[NOVA] Mouse Hook desativado: __index global pesa demais aqui. Silent aim segue no modo raycast.")
                    else
                        releaseHooks()
                        State.silentAim = false
                        aimPosition, target = nil, nil
                        mouseTarget, hookTarget = nil, nil
                        warn("[NOVA] Silent Aim desativado: travamento detectado neste executor.")
                    end
                    if N.render and N.currentCategory then
                        pcall(N.render, N.currentCategory)
                    end
                end
            else
                slowFrames, dtSum, dtCount = 0, 0, 0
            end
        else
            -- Remove os hooks quando o silent aim é desligado.
            if indexHooked or namecallHooked then releaseHooks() end
            target, aimPosition, targetUntil = nil, nil, 0
            mouseTarget, hookTarget = nil, nil
            slowFrames, dtSum, dtCount = 0, 0, 0
            slowWindowAt = os.clock()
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
        mouseTarget, hookTarget = nil, nil
        hookCamera, originCFrame, unitRay = nil, nil, nil
        slowFrames = 0
        slowWindowAt = 0
        dtSum, dtCount = 0, 0
        targetUntil = 0
        nextAcquireAt = 0
        visibilityCache = {}
        npcCache = {}
        npcCacheAt = 0
        pingCache, pingCacheAt = 0, -1e9
    end,
}
