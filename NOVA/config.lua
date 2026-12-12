-- NOVA/config.lua — estado + tema
local N = getgenv().NOVA or {}
getgenv().NOVA = N

N.State = {
    -- Aim
    silentAim = false,
    teamCheck = false,
    wallCheck = false,
    fovCheck = true,
    targetPart = "Head",
    aimPriority = "Center",
    targetLock = 12,
    predictive = false,
    predictionTime = 100,
    targetNpcs = false,
    maxDistance = 0,
    aimMouseHook = false,
    hitboxAim = true,
    cameraSnap = false,
    snapStrength = 60,
    -- ESP
    playerEsp = false,
    nameEsp = false,
    boxEsp = false,
    healthEsp = false,
    distanceEsp = false,
    tracerEsp = false,
    -- FOV
    showFov = true,
    fovSize = 300,
    fovTransparency = 50,
    fovColor = "Purple",
    -- FPS
    fpsCounter = true,
    perfGraph = false,
    frameTime = false,
    fpsPosition = "Top Left",
    -- Settings
    compact = false,
    floatingButton = true,
    theme = "Purple Dark",
}

-- Tema principal (Purple Dark refinado)
-- Mantém as chaves novas (Surface/Accent/Text/...) e os aliases legados
-- (Button/Purple/White/Green) usados por esp.lua, fov.lua e componentes.
N.Theme = {
    Background = Color3.fromRGB(10, 8, 18),      -- preto arroxeado
    Panel      = Color3.fromRGB(20, 16, 32),      -- superfície escura
    Surface    = Color3.fromRGB(30, 24, 48),      -- cards / botões
    Button     = Color3.fromRGB(44, 36, 66),      -- trilho/controle inativo
    Accent     = Color3.fromRGB(130, 80, 255),    -- violeta principal
    AccentGlow = Color3.fromRGB(160, 120, 255),   -- brilho suave
    Text       = Color3.fromRGB(240, 238, 255),   -- texto principal
    Muted      = Color3.fromRGB(140, 135, 170),   -- texto secundário
    Success    = Color3.fromRGB(80, 200, 140),    -- verde de status
    Outline    = Color3.fromRGB(60, 50, 90),      -- bordas discretas
    Danger     = Color3.fromRGB(220, 80, 90),     -- fechar / alerta
    -- aliases legados (não remover: contratos da UI/ESP/FOV)
    Purple     = Color3.fromRGB(130, 80, 255),
    White      = Color3.fromRGB(240, 238, 255),
    Green      = Color3.fromRGB(80, 200, 140),
}

N.ThemePresets = {
    ["Purple Dark"] = {
        Background = Color3.fromRGB(10, 8, 18),
        Panel      = Color3.fromRGB(20, 16, 32),
        Surface    = Color3.fromRGB(30, 24, 48),
        Button     = Color3.fromRGB(44, 36, 66),
        Accent     = Color3.fromRGB(130, 80, 255),
        AccentGlow = Color3.fromRGB(160, 120, 255),
        Text       = Color3.fromRGB(240, 238, 255),
        Muted      = Color3.fromRGB(140, 135, 170),
        Success    = Color3.fromRGB(80, 200, 140),
        Outline    = Color3.fromRGB(60, 50, 90),
        Danger     = Color3.fromRGB(220, 80, 90),
        Purple     = Color3.fromRGB(130, 80, 255),
        White      = Color3.fromRGB(240, 238, 255),
        Green      = Color3.fromRGB(80, 200, 140),
    },
    ["Blue Dark"] = {
        Background = Color3.fromRGB(8, 12, 22),
        Panel      = Color3.fromRGB(16, 22, 38),
        Surface    = Color3.fromRGB(24, 32, 52),
        Button     = Color3.fromRGB(36, 46, 72),
        Accent     = Color3.fromRGB(70, 130, 240),
        AccentGlow = Color3.fromRGB(100, 160, 255),
        Text       = Color3.fromRGB(235, 240, 250),
        Muted      = Color3.fromRGB(130, 145, 175),
        Success    = Color3.fromRGB(70, 190, 140),
        Outline    = Color3.fromRGB(45, 60, 95),
        Danger     = Color3.fromRGB(220, 80, 90),
        Purple     = Color3.fromRGB(70, 130, 240),
        White      = Color3.fromRGB(235, 240, 250),
        Green      = Color3.fromRGB(70, 190, 140),
    },
    ["Red Dark"] = {
        Background = Color3.fromRGB(18, 10, 12),
        Panel      = Color3.fromRGB(30, 18, 22),
        Surface    = Color3.fromRGB(44, 28, 34),
        Button     = Color3.fromRGB(58, 38, 46),
        Accent     = Color3.fromRGB(220, 80, 90),
        AccentGlow = Color3.fromRGB(255, 120, 130),
        Text       = Color3.fromRGB(245, 238, 240),
        Muted      = Color3.fromRGB(170, 150, 155),
        Success    = Color3.fromRGB(65, 180, 125),
        Outline    = Color3.fromRGB(80, 50, 60),
        -- distinto do Accent para o mapeamento de tema não ser ambíguo
        Danger     = Color3.fromRGB(185, 55, 65),
        Purple     = Color3.fromRGB(220, 80, 90),
        White      = Color3.fromRGB(245, 238, 240),
        Green      = Color3.fromRGB(65, 180, 125),
    },
}

N.FOV_COLORS = {
    Purple = Color3.fromRGB(130, 80, 255),
    White  = Color3.fromRGB(240, 238, 255),
    Red    = Color3.fromRGB(255, 80, 80),
    Blue   = Color3.fromRGB(80, 140, 255),
    Green  = Color3.fromRGB(80, 220, 140),
}