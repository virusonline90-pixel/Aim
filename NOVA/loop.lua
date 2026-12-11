-- NOVA/loop.lua — loop de render com proteção por módulo
local RunService = game:GetService("RunService")
local N = getgenv().NOVA

local lastWarn = {}

local function run(name, fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then
        local now = os.clock()
        if (lastWarn[name] or 0) + 5 < now then
            lastWarn[name] = now
            warn(("[NOVA] erro em %s: %s"):format(name, tostring(err)))
        end
    end
end

N.loopConn = RunService.RenderStepped:Connect(function(dt)
    run("aim", N.aim and N.aim.update, dt)
    run("fov", N.fov and N.fov.update, dt)
    run("fps", N.fps and N.fps.update, dt)
    run("esp", N.esp and N.esp.update, dt)
end)
