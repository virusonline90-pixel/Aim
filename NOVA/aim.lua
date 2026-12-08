-- NOVA/aim.lua — silent aim com hooks client + FireServer + hitbox expand
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local target, aimPosition, targetUntil = nil, nil, 0
local frame = 0
local internalCall = false
local visibilityCache = {}

local ORIENTATION_PARTS = {
    HumanoidRootPart = true,
    Torso            = true,
    UpperTorso       = true,
    LowerTorso       = true,
    Head             = true,
}

local hitboxPart, hitboxOriginalSize = nil, nil

local function isDeadCharacter(char)
    if not char then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return true end
    if char:FindFirstChildOfClass("ForceField") then return true end
    for _, a in ipairs({"Dead","dead","IsDead"}) do
        if char:GetAttribute(a) == true then return true end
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
    local c = visibilityCache[part]
    if c and (now - c.ts) < 0.10 then return c.visible end
    local origin = Workspace.CurrentCamera.CFrame.Position
    local params = RaycastParams.new()
    local ok, t = pcall(function() return Enum.RaycastFilterType.Exclude end)
    params.FilterType = ok and t or Enum.RaycastFilterType.Blacklist
    local filter = { player.Character }
    if part.Parent then table.insert(filter, part.Parent) end
    params.FilterDescendantsInstances = filter
    internalCall = true
    local hit = Workspace:Raycast(origin, part.Position - origin, params)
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

local function scoreCandidate(part, center, cam)
    local pos, onScreen = cam:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then return nil end
    local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
    if d > State.fovSize then return nil end
    if not isVisible(part) then return nil end
    if State.aimPriority == "Distance" then
        return (cam.CFrame.Position - part.Position).Magnitude
    elseif State.aimPriority == "Health" then
        local hum = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or 9999
    end
    return d
end

local function candidates()
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and not isDeadCharacter(plr.Character) then
            if not (State.teamCheck and plr.Team and plr.Team == player.Team) then
                local part = getAimPart(plr.Character)
                if part then out[#out + 1] = part end
            end
        end
    end
    return out
end

local function pickTarget()
    local cam = Workspace.CurrentCamera
    local center = cam.ViewportSize * 0.5
    if target and target.Parent and targetUntil > frame then
        if scoreCandidate(target, center, cam) then return target end
        targetUntil = 0
    end
    local best, bestDist = nil, math.huge
    for _, part in ipairs(candidates()) do
        local s = scoreCandidate(part, center, cam)
        if s and s < bestDist then best, bestDist = part, s end
    end
    if best then
        target = best
        targetUntil = frame + (State.targetLock or 12)
    end
    return best
end

-- hitbox expand
local function updateHitbox()
    if not State.expandHitbox then
        if hitboxPart and hitboxPart.Parent and hitboxOriginalSize then
            pcall(function() hitboxPart.Size = hitboxOriginalSize end)
        end
        hitboxPart, hitboxOriginalSize = nil, nil
        return
    end

    local char = target and target.Parent
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp == hitboxPart then return end

    if hitboxPart and hitboxPart.Parent and hitboxOriginalSize then
        pcall(function() hitboxPart.Size = hitboxOriginalSize end)
    end
    if hrp then
        hitboxOriginalSize = hrp.Size
        pcall(function() hrp.Size = Vector3.new(100, 100, 100) end)
        hitboxPart = hrp
    else
        hitboxPart, hitboxOriginalSize = nil, nil
    end
end

-- cframes derivados
local function hitCFrame()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    local dir = aimPosition - camPos
    if dir.Magnitude < 0.001 then return CFrame.new(aimPosition) end
    return CFrame.new(aimPosition, aimPosition + dir)
end

local function originCFrame()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    if (aimPosition - camPos).Magnitude < 0.001 then return Workspace.CurrentCamera.CFrame end
    return CFrame.lookAt(camPos, aimPosition)
end

local function unitRay()
    local camPos = Workspace.CurrentCamera.CFrame.Position
    local dir = aimPosition - camPos
    if dir.Magnitude < 0.001 then return Ray.new(camPos, Vector3.new(0,0,-1)) end
    return Ray.new(camPos, dir.Unit)
end

-- hook __index (mouse / camera / CFrame / MoveDirection)
local oldIndex
oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
    if State.silentAim and aimPosition then
        if self == mouse then
            if key == "Hit" then return hitCFrame()
            elseif key == "Target" then return target
            elseif key == "UnitRay" then return unitRay()
            elseif key == "Origin" then return originCFrame() end
        end
        if key == "CFrame" and typeof(self) == "Instance" and self:IsA("BasePart") then
            local char = player.Character
            if char and ORIENTATION_PARTS[self.Name] and self:IsDescendantOf(char) then
                return CFrame.lookAt(self.Position, aimPosition)
            end
        end
        if key == "MoveDirection" and typeof(self) == "Instance" and self:IsA("Humanoid") then
            local char = player.Character
            if char and self == char:FindFirstChildOfClass("Humanoid") then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then return (aimPosition - hrp.Position).Unit end
            end
        end
    end
    return oldIndex(self, key)
end))

-- hook __namecall (namecall + FireServer/InvokeServer)
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    if internalCall or not State.silentAim or not aimPosition then
        return oldNamecall(self, ...)
    end

    local m = getnamecallmethod()

    -- reescrever remotes
    if State.hookRemote and (m == "FireServer" or m == "InvokeServer") then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local charPos = hrp and hrp.Position or aimPosition

        local argCount = select("#", ...)
        if argCount >= 2 then
            local args = {...}
            local replaced = false
            for i = 2, argCount do
                if typeof(args[i]) == "Vector3" then
                    -- magnitude baixa = direção unitária; alta = posição
                    if args[i].Magnitude > 0.1 and args[i].Magnitude < 2 then
                        args[i] = (aimPosition - charPos).Unit
                    else
                        args[i] = aimPosition
                    end
                    replaced = true
                    break
                end
            end
            if replaced then
                return oldNamecall(unpack(args, 1, argCount))
            end
        end
    end

    -- Camera rays
    if (m == "ScreenPointToRay" or m == "ViewportPointToRay") and self == Workspace.CurrentCamera then
        return unitRay()
    end

    -- char:GetPivot
    if m == "GetPivot" and self == player.Character then
        local realPivot = oldNamecall(self)
        if realPivot then
            return CFrame.lookAt(realPivot.Position, aimPosition)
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
            target, aimPosition, targetUntil = nil, nil, 0
        end
        updateHitbox()
        if frame % 120 == 0 then
            for k in pairs(visibilityCache) do
                if not k.Parent then visibilityCache[k] = nil end
            end
        end
    end,
    cleanup = function()
        if oldIndex then hookmetamethod(game, "__index", oldIndex); oldIndex = nil end
        if oldNamecall then hookmetamethod(game, "__namecall", oldNamecall); oldNamecall = nil end
        if hitboxPart and hitboxPart.Parent and hitboxOriginalSize then
            pcall(function() hitboxPart.Size = hitboxOriginalSize end)
        end
        hitboxPart, hitboxOriginalSize = nil, nil
        target, aimPosition, targetUntil = nil, nil, 0
        visibilityCache = {}
    end,
}
