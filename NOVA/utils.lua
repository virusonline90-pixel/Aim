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
    return object
end

function N.Round(object, radius)
    N.Create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end