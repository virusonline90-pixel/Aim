-- NOVA/unload.lua — limpeza total
local N = getgenv().NOVA

function N.unload()
    if N.loopConn then
        pcall(function() N.loopConn:Disconnect() end)
        N.loopConn = nil
    end

    for _, conn in ipairs(N.conns or {}) do
        pcall(function() conn:Disconnect() end)
    end
    N.conns = {}

    if N.clearUI then pcall(N.clearUI) end

    if N.aim and N.aim.cleanup then pcall(N.aim.cleanup) end
    if N.esp and N.esp.cleanup then pcall(N.esp.cleanup) end
    if N.fov and N.fov.cleanup then pcall(N.fov.cleanup) end

    if N.Loading and N.Loading._gui then
        pcall(function() N.Loading._gui:Destroy() end)
        N.Loading._gui = nil
    end

    if N.gui then
        pcall(function() N.gui:Destroy() end)
        N.gui = nil
    end

    getgenv().NOVA_Unload = nil
    getgenv().NOVA = nil
end

getgenv().NOVA_Unload = N.unload