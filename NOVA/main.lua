-- NOVA/main.lua — orquestrador local + GitHub raw local
local DEFAULT_RAW = "https://raw.githubusercontent.com/virusonline90-pixel/Aim/refs/heads/main/NOVA/"

local FILES = {
    "config",
    "loading",   -- tela de carregamento primeiro
    "utils",
    "unload",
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

-- ═════════════════════════════════════════════════════════════
-- Funções auxiliares (inalteradas)
-- ═════════════════════════════════════════════════════════════
local function normalizeBase(base)
    if type(base) ~= "string" or base == "" then return DEFAULT_RAW end
    if base:sub(-1) ~= "/" then base = base .. "/" end
    return base
end

local RAW_BASE = normalizeBase(getgenv().NOVA_REMOTE_BASE)

local function fileExists(path)
    if typeof(isfile) ~= "function" then return false end
    local ok, res = pcall(isfile, path)
    return ok and res == true
end

local function resolvePrefix()
    local override = getgenv().NOVA_PATH
    if type(override) == "string" and override ~= "" then
        if override:sub(-1) ~= "/" then override = override .. "/" end
        return override
    end
    for _, prefix in ipairs({ "NOVA/", "./NOVA/", "", "/storage/emulated/0/NOVA/" }) do
        if fileExists(prefix .. "main.lua") then
            return prefix
        end
    end
    return "NOVA/"
end

local PREFIX = resolvePrefix()

local function httpGet(url)
    local okGet, fn = pcall(function() return game.HttpGet end)
    if okGet and type(fn) == "function" then
        local ok, body = pcall(fn, game, url)
        if ok and type(body) == "string" and body ~= "" then return body end
    end
    if typeof(request) == "function" then
        local ok, res = pcall(request, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
            return res.Body
        end
    end
    if typeof(http_request) == "function" then
        local ok, res = pcall(http_request, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
            return res.Body
        end
    end
    return nil
end

local forceRemote = getgenv().NOVA_FORCE_REMOTE == true

local function fetchSource(name)
    local path = PREFIX .. name .. ".lua"
    if not forceRemote and typeof(readfile) == "function" and fileExists(path) then
        local ok, src = pcall(readfile, path)
        if ok and type(src) == "string" and #src > 0 then
            return src, "local"
        end
    end
    local url = RAW_BASE .. name .. ".lua"
    local body = httpGet(url)
    if not body then
        error(("nao consegui baixar %s (nem local nem remoto)"):format(url), 0)
    end
    if body:find("404: Not Found", 1, true)
        or body:lower():find("<!doctype html", 1, true) then
        error(("resposta invalida de %s"):format(url), 0)
    end
    return body, "remoto"
end

if typeof(loadstring) ~= "function" then
    error("NOVA: executor sem loadstring.", 0)
end

if getgenv().NOVA_Unload then
    pcall(getgenv().NOVA_Unload)
end
getgenv().NOVA = nil
getgenv().NOVA_Unload = nil

-- ═════════════════════════════════════════════════════════════
-- Carregamento com tela de progresso
-- ═════════════════════════════════════════════════════════════
local ok, err = pcall(function()
    local sources, origins = {}, {}
    local total = #FILES

    -- 1) Baixar todos os arquivos
    for i, name in ipairs(FILES) do
        local src, origin = fetchSource(name)
        sources[name] = src
        origins[name] = origin

        -- Atualizar loading (se já existir)
        local N = getgenv().NOVA
        if N and N.Loading and name ~= "loading" then
            local pct = (i / total) * 100
            N.Loading.setProgress(pct, "Loading " .. name .. "...")
        end
    end

    -- 2) Executar na ordem correta
    for i, name in ipairs(FILES) do
        local chunk, compileErr = loadstring(sources[name], "@NOVA/" .. name .. ".lua")
        if not chunk then
            error(("falha ao compilar %s -> %s"):format(name, compileErr), 0)
        end
        local runOk, runErr = pcall(chunk)
        if not runOk then
            error(("falha ao executar %s -> %s"):format(name, runErr), 0)
        end

        -- Atualizar progresso após execução
        local N = getgenv().NOVA
        if N and N.Loading and name ~= "loading" then
            local pct = ((i + 1) / total) * 100
            N.Loading.setProgress(math.min(pct, 99), "Finalizing...")
        end
    end

    -- 3) Finalizar tela de carregamento
    local N = getgenv().NOVA
    if N and N.Loading then
        N.Loading.finish()
    end
end)

if not ok then
    if getgenv().NOVA_Unload then pcall(getgenv().NOVA_Unload) end
    getgenv().NOVA = nil
    getgenv().NOVA_Unload = nil
    error("NOVA: " .. tostring(err), 0)
end

print("NOVA UI loaded successfully!")