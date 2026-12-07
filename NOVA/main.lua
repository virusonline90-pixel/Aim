-- NOVA/main.lua — orquestrador remoto
-- Run: loadstring(game:HttpGet("https://raw.githubusercontent.com/virusonline90-pixel/Aim/refs/heads/main/NOVA/main.lua"))()

local BASE_URL = "https://raw.githubusercontent.com/virusonline90-pixel/Aim/refs/heads/main/NOVA/"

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

-- Reexecução limpa
if getgenv().NOVA_Unload then
    pcall(getgenv().NOVA_Unload)
end
getgenv().NOVA = nil

local function fetch(url)
    local body
    if syn and syn.request then
        local ok, res = pcall(syn.request, { Url = url, Method = "GET" })
        if ok and res and res.Body then body = res.Body end
    end
    if not body then
        body = game:HttpGet(url)
    end
    if type(body) ~= "string" or #body == 0 then
        error(("NOVA: resposta vazia de %s"):format(url))
    end
    return body
end

for _, name in ipairs(FILES) do
    local url = BASE_URL .. name .. ".lua"
    local src = fetch(url)
    local chunk, compileErr = loadstring(src, "@" .. url)
    if not chunk then
        error(("NOVA: falha ao compilar %s -> %s"):format(url, compileErr))
    end
    local ok, runErr = pcall(chunk)
    if not ok then
        error(("NOVA: falha ao executar %s -> %s"):format(url, runErr))
    end
end

print("NOVA UI loaded successfully!")
