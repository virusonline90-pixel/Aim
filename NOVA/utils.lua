-- NOVA/utils.lua — helpers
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