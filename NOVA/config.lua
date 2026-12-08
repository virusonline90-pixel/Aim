-- NOVA/config.lua — estado + tema
local N = getgenv().NOVA or {}
getgenv().NOVA = N

N.State = {
    silentAim       = false,
    teamCheck       = false,
    wallCheck       = false,
    targetPart      = "Head",

    aimPriority     = "Center",
    targetLock      = 12,
    predictive      = false,
    expandHitbox    = false,
    hookRemote      = true,

    fovMode         = true,   -- true = filtra por FOV ; false = só distância
    maxDistance     = 900,    -- limite em studs quando fovMode = false

    playerEsp       = false,
    nameEsp         = false,
    boxEsp          = false,
    healthEsp       = false,
    distanceEsp     = false,
    tracerEsp       = false,

    showFov         = true,
    fovSize         = 300,
    fovTransparency = 50,
    fovColor        = "Purple",

    fpsCounter      = true,
    perfGraph       = false,
    frameTime       = false,
    fpsPosition     = "Top Left",

    compact         = false,
    floatingButton  = true,
    theme           = "Purple Dark",
}

N.Theme = {
    Background = Color3.fromRGB(18,17,27),
    Panel      = Color3.fromRGB(29,27,42),
    Button     = Color3.fromRGB(43,39,60),
    Purple     = Color3.fromRGB(145,100,255),
    White      = Color3.fromRGB(240,238,248),
    Muted      = Color3.fromRGB(155,150,175),
    Green      = Color3.fromRGB(65,180,125),
}

N.ThemePresets = {
    ["Purple Dark"] = {
        Background = Color3.fromRGB(18,17,27),
        Panel      = Color3.fromRGB(29,27,42),
        Button     = Color3.fromRGB(43,39,60),
        Purple     = Color3.fromRGB(145,100,255),
        White      = Color3.fromRGB(240,238,248),
        Muted      = Color3.fromRGB(155,150,175),
        Green      = Color3.fromRGB(65,180,125),
    },
    ["Blue Dark"] = {
        Background = Color3.fromRGB(13,18,29),
        Panel      = Color3.fromRGB(22,29,44),
        Button     = Color3.fromRGB(35,45,65),
        Purple     = Color3.fromRGB(80,140,240),
        White      = Color3.fromRGB(235,240,250),
        Muted      = Color3.fromRGB(140,155,180),
        Green      = Color3.fromRGB(70,190,140),
    },
    ["Red Dark"] = {
        Background = Color3.fromRGB(24,14,16),
        Panel      = Color3.fromRGB(40,24,27),
        Button     = Color3.fromRGB(58,38,42),
        Purple     = Color3.fromRGB(220,80,90),
        White      = Color3.fromRGB(245,238,240),
        Muted      = Color3.fromRGB(180,150,155),
        Green      = Color3.fromRGB(65,180,125),
    },
}

N.FOV_COLORS = {
    Purple = Color3.fromRGB(145,100,255),
    White  = Color3.fromRGB(240,238,248),
    Red    = Color3.fromRGB(255,80,80),
    Blue   = Color3.fromRGB(80,140,255),
    Green  = Color3.fromRGB(80,220,140),
}
