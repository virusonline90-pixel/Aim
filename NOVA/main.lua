-- NOVA/main.lua — orquestrador
local function resolvePrefix()
    local override = getgenv().NOVA_PATH
    if type(override) == "string" and override ~= "" then
        if override:sub(-1) ~= "/" then override = override .. "/" end
        return override
    end
    if typeof(isfile) ~= "function" then return "NOVA/" end
    for _, prefix in ipairs({ "NOVA/", "./NOVA/", "", "/storage/emulated/0/NOVA/" }) do
        local ok, exists = pcall(isfile, prefix .. "main.lua")
        if ok and exists then return prefix end
    end
    return "NOVA/"
end

local PREFIX = resolvePrefix()
local FILES = {
    "config",
    "utils",
    "unload",     -- carrega cedo para permitir limpeza se algo falhar
    "ui",
    "components",
    "aim",
    "esp",
    "fov",
    "fps",
    "render",
    "navigation",
    "loop",
}

local function fileExists(path)
    if typeof(isfile) ~= "function" then return true end
    local ok, res = pcall(isfile, path)
    return ok and res
end

if typeof(readfile) ~= "function" or typeof(loadstring) ~= "function" then
    error("NOVA: executor sem readfile/loadstring; nao da para carregar os modulos.", 0)
end

if getgenv().NOVA_Unload then
    pcall(getgenv().NOVA_Unload)
end
getgenv().NOVA        = nil
getgenv().NOVA_Unload = nil

local ok, err = pcall(function()
    for _, name in ipairs(FILES) do
        local path = PREFIX .. name .. ".lua"
        if not fileExists(path) then
            error(("arquivo ausente -> %s"):format(path), 0)
        end

        local src = readfile(path)
        if not src or src == "" then
            error(("readfile vazio -> %s"):format(path), 0)
        end

        local chunk, compileErr = loadstring(src, "@" .. path)
        if not chunk then
            error(("falha ao compilar %s -> %s"):format(path, compileErr), 0)
        end

        local runOk, runErr = pcall(chunk)
        if not runOk then
            error(("falha ao executar %s -> %s"):format(path, runErr), 0)
        end
    end
end)

if not ok then
    if getgenv().NOVA_Unload then pcall(getgenv().NOVA_Unload) end
    getgenv().NOVA        = nil
    getgenv().NOVA_Unload = nil
    error("NOVA: " .. tostring(err), 0)
end

print("NOVA UI loaded successfully!")
