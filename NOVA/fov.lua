-- NOVA/fov.lua — círculo de FOV
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local circle = nil
if Drawing and Drawing.new then
    local ok, obj = pcall(Drawing.new, "Circle")
    if ok then circle = obj end
end

if circle then
    circle.Thickness = 1
    circle.Filled    = false
    circle.NumSides  = 64
    circle.Visible   = false
end

-- O círculo não precisa ser redesenhado a 60 FPS; 30 Hz é suficiente.
local FOV_INTERVAL = 1 / 30
local fovAccum = 0

N.fov = {
    update = function(dt)
        if not circle then return end
        if not State.showFov then
            if circle.Visible then circle.Visible = false end
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then
            if circle.Visible then circle.Visible = false end
            return
        end

        fovAccum = fovAccum + (dt or 1 / 60)
        if fovAccum < FOV_INTERVAL then return end
        fovAccum = 0

        local color = N.FOV_COLORS[State.fovColor] or N.Theme.Purple
        circle.Visible      = true
        circle.Position     = camera.ViewportSize * 0.5
        circle.Radius       = math.clamp(State.fovSize or 300, 5, 4000)
        circle.Transparency = math.clamp(1 - ((State.fovTransparency or 0) / 100), 0, 1)
        circle.Color        = color
    end,
    cleanup = function()
        if circle then
            pcall(function() circle:Remove() end)
            circle = nil
        end
    end,
}
