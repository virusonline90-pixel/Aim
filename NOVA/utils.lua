-- NOVA/utils.lua — helpers
local TweenService = game:GetService("TweenService")
local N = getgenv().NOVA

N.conns = {}

function N.track(conn)
    table.insert(N.conns, conn)
    return conn
end

function N.Create(class, properties, parent)
    local object = Instance.new(class)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    if parent ~= nil and parent == N.Content and object:IsA("GuiObject") then
        N.contentOrder = (N.contentOrder or 0) + 1
        object.LayoutOrder = N.contentOrder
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