-- NOVA/unload.lua — limpeza total
local N = getgenv().NOVA

function N.unload()
    if N.loopConn then
        N.loopConn:Disconnect()
        N.loopConn = nil
    end

    for _, conn in ipairs(N.conns or {}) do
        pcall(function() conn:Disconnect() end)
    end
    N.conns = {}

    if N.aim and N.aim.cleanup then N.aim.cleanup() end
    if N.esp and N.esp.cleanup then N.esp.cleanup() end
    if N.fov and N.fov.cleanup then N.fov.cleanup() end

    if N.gui then
        pcall(function() N.gui:Destroy() end)
        N.gui = nil
    end

    getgenv().NOVA_Unload = nil
    getgenv().NOVA        = nil
end

getgenv().NOVA_Unload = N.unload