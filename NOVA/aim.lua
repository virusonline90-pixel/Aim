-- NOVA/aim.lua — silent aim com FOV funcional, lock em segundos e hook por remote
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

local target, aimPosition, targetTime = nil, nil, 0
local internalCall = false
local frame = 0
local visibilityCache = {}

local LOCK_DURATION = 1.5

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

-- Score de candidato: respeita fovMode e distância
local function scoreCandidate(part, center, cam)
    local pos, onScreen = cam:WorldToViewportPoint(part.Position)
    if not onScreen or pos.Z <= 0 then
        if State.fovMode then return nil end
    end

    if State.fovMode then
        local screenDist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if screenDist > State.fovSize then return nil end
    end

    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if myRoot then
        local worldDist = (part.Position - myRoot.Position).Magnitude
        if worldDist > State.maxDistance then return nil end
    end

    if not isVisible(part) then return nil end

    if State.aimPriority == "Distance" then
        local myRoot2 = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        return myRoot2 and (part.Position - myRoot2.Position).Magnitude or 0
    elseif State.aimPriority == "Health" then
        local hum = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
        return hum and hum.Health or 9999
    end

    if State.fovMode and onScreen then
        return (Vector2.new(pos.X, pos.Y) - center).Magnitude
    end
    local myRoot3 = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    return myRoot3 and (part.Position - myRoot3.Position).Magnitude or 0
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

    if target and target.Parent and (tick() - targetTime) < LOCK_DURATION then
        local s = scoreCandidate(target, center, cam)
        if s then return target end
        targetTime = 0
    end

    local best, bestScore = nil, math.huge
    for _, part in ipairs(candidates()) do
        local s = scoreCandidate(part, center, cam)
        if s and s < bestScore then best, bestScore = part, s end
    end

    if best then
        target = best
        targetTime = tick()
    end
    return best
end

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

local REMOTE_HANDLERS = {
    ["ShootGunEvent"] = function(...)
        local a, b = ...
        if typeof(a) == "Vector3" and type(b) == "table" and #b ~= 0 then
            return aimPosition, { target }
        end
        return ...
    end,
    ["RemoteEvent"] = function(...)
        local a, b = ...
        if typeof(a) == "Vector3" and not b then
            return aimPosition
        elseif a == "TAP" and typeof(b) == "Vector3" then
            return "TAP", aimPosition
        end
        return ...
    end,
    ["RegisterAttack"] = function(...)
        local a, b = ...
        if typeof(a) == "Vector3" then
            return aimPosition, b
        end
        return ...
    end,
}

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
            local names = {HumanoidRootPart=true, Torso=true, UpperTorso=true, LowerTorso=true, Head=true}
            if char and names[self.Name] and self:IsDescendantOf(char) then
                return CFrame.lookAt(self.Position, aimPosition)
            end
        end
    end
    return oldIndex(self, key)
end))

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    if not internalCall and State.silentAim and aimPosition then
        local m = getnamecallmethod()

        if State.hookRemote and (m == "FireServer" or m == "InvokeServer") then
            local remoteName = self.Name
            local handler = REMOTE_HANDLERS[remoteName]
            if handler then
                local args = {pcall(handler, ...)}
                if args[1] and args[2] ~= nil then
                    table.remove(args, 1)
                    return oldNamecall(self, unpack(args))
                end
            end
        end

        if (m == "ScreenPointToRay" or m == "ViewportPointToRay")
            and self == Workspace.CurrentCamera then
            return unitRay()
        end

        if m == "GetPivot" and self == player.Character then
            local realPivot = oldNamecall(self)
            if realPivot then
                return CFrame.lookAt(realPivot.Position, aimPosition)
            end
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
                if State.predictive then
                    local vel = t.AssemblyLinearVelocity or Vector3.zero
                    aimPosition = t.Position + vel * 0.08
                else
                    aimPosition = t.Position
                end
            else
                aimPosition = nil
            end
        else
            target, aimPosition, targetTime = nil, nil, 0
        end

        if frame % 120 == 0 then
            for k in pairs(visibilityCache) do
                if not k.Parent then visibilityCache[k] = nil end
            end
        end
    end,
    cleanup = function()
        if oldIndex then hookmetamethod(game, "__index", oldIndex); oldIndex = nil end
        if oldNamecall then hookmetamethod(game, "__namecall", oldNamecall); oldNamecall = nil end
        target, aimPosition, targetTime = nil, nil, 0
        visibilityCache = {}
    end,
}
