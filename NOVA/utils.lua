-- NOVA/utils.lua — helpers
local TweenService = game:GetService("TweenService")
local N = getgenv().NOVA

N.conns = {}
N.uiConns = {}

--- Conexões criadas pelos componentes visuais (desconectadas ao trocar de aba).
function N.trackUI(conn)
    table.insert(N.uiConns, conn)
    return conn
end

--- Desconecta tudo que pertence à tela atual (evita acúmulo de handlers).
function N.clearUI()
    for _, conn in ipairs(N.uiConns or {}) do
        pcall(function() conn:Disconnect() end)
    end
    N.uiConns = {}
end

-- Contadores de LayoutOrder por container (chave fraca: não prende instâncias).
local layoutOrders = setmetatable({}, { __mode = "k" })

--- Reinicia a ordenação automática de um container (usado ao limpar o conteúdo).
function N.ResetLayout(parent)
    if parent ~= nil then
        layoutOrders[parent] = nil
    end
end

function N.track(conn)
    table.insert(N.conns, conn)
    return conn
end

function N.Create(class, properties, parent)
    properties = properties or {}
    local object = Instance.new(class)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent

    -- Qualquer GuiObject dentro de um UIListLayout recebe LayoutOrder crescente
    -- para preservar a ordem de criação (sem empates ordenados por nome).
    if parent ~= nil and object:IsA("GuiObject") then
        local layout = parent:FindFirstChildOfClass("UIListLayout")
        if layout then
            local explicit = properties.LayoutOrder
            if explicit ~= nil then
                layoutOrders[parent] = math.max(layoutOrders[parent] or 0, explicit)
            else
                local order = (layoutOrders[parent] or 0) + 1
                layoutOrders[parent] = order
                object.LayoutOrder = order
            end
        elseif parent == N.Content then
            N.contentOrder = (N.contentOrder or 0) + 1
            object.LayoutOrder = N.contentOrder
        end
    end

    return object
end

function N.Round(object, radius)
    N.Create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end

function N.Stroke(object, color, thickness, transparency)
    return N.Create("UIStroke", {
        Color = color or N.Theme.Outline,
        Thickness = thickness or 1,
        Transparency = transparency or 0.4,
    }, object)
end

--- Anima um objeto com TweenService.
function N.tween(object, properties, duration, style, direction)
    local info = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(object, info, properties)
    t:Play()
    return t
end

--- Fade de transparência (BackgroundTransparency ou TextTransparency).
function N.fade(object, target, duration, property)
    property = property or "BackgroundTransparency"
    return N.tween(object, { [property] = target }, duration or 0.25)
end