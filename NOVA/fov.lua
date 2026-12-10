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

N.fov = {
    update = function()
        if not circle then return end
        if not State.showFov then
            circle.Visible = false
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then
            circle.Visible = false
            return
        end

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
