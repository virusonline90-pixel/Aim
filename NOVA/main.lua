-- NOVA/main.lua — orquestrador
local PREFIX = "NOVA/"
local FILES = {
    "config",
    "utils",
    "ui",
    "components",
    "aim",
    "esp",
    "fov",
    "fps",
    "render",
    "navigation",
    "loop",
    "unload",
}

local function fileExists(path)
    if typeof(isfile) ~= "function" then return true end
    local ok, res = pcall(isfile, path)
    return ok and res
end

if getgenv().NOVA_Unload then
    pcall(getgenv().NOVA_Unload)
end
getgenv().NOVA = nil

for _, name in ipairs(FILES) do
    local path = PREFIX .. name .. ".lua"
    if not fileExists(path) then
        error(("NOVA: arquivo ausente -> %s"):format(path))
    end
    local src = readfile(path)
    local chunk, err = loadstring(src, "@" .. path)
    if not chunk then
        error(("NOVA: falha ao compilar %s -> %s"):format(path, err))
    end
    local ok, runErr = pcall(chunk)
    if not ok then
        error(("NOVA: falha ao executar %s -> %s"):format(path, runErr))
    end
end

print("NOVA UI loaded successfully!")
