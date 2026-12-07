-- NOVA/fov.lua — círculo de FOV
local Workspace = game:GetService("Workspace")

local N     = getgenv().NOVA
local State = N.State

local circle = Drawing and Drawing.new("Circle") or nil
if circle then
    circle.Thickness = 1
    circle.Filled    = false
    circle.NumSides  = 60
end

N.fov = {
    update = function()
        if not circle then return end
        if State.showFov then
            local camera = Workspace.CurrentCamera
            local color  = N.FOV_COLORS[State.fovColor] or N.Theme.Purple
            circle.Visible      = true
            circle.Position     = camera.ViewportSize * 0.5
            circle.Radius       = State.fovSize
            circle.Transparency = 1 - (State.fovTransparency / 100)
            circle.Color        = color
        else
            circle.Visible = false
        end
    end,
    cleanup = function()
        if circle then
            pcall(function() circle:Remove() end)
            circle = nil
        end
    end,
}