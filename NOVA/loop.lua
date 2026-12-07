-- NOVA/loop.lua — loop de render
local RunService = game:GetService("RunService")
local N = getgenv().NOVA

N.loopConn = RunService.RenderStepped:Connect(function(dt)
    N.aim.update()
    N.fov.update()
    N.fps.update(dt)
    N.esp.update()
end)