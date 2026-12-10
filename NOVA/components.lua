-- NOVA/components.lua — Label, ClearContent, Toggle, Slider, Dropdown
local UIS = game:GetService("UserInputService")

local N      = getgenv().NOVA
local Theme  = N.Theme
local State  = N.State
local Create = N.Create
local Round  = N.Round

function N.ClearContent()
    N.contentOrder = 0
    for _, v in ipairs(N.Content:GetChildren()) do
        if not v:IsA("UIListLayout") then
            v:Destroy()
        end
    end
end

function N.Label(text, size, color, height)
    return Create("TextLabel", {
        Size = UDim2.new(1,0,0,height or 25),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, N.Content)
end

function N.Toggle(name, key, onChange)
    local state = State[key] == true

    local row = Create("Frame", {
        Size = UDim2.new(1,-3,0,39),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, N.Content)
    Round(row,7)

    Create("TextLabel", {
        Size = UDim2.new(0.7,0,1,0),
        Position = UDim2.fromOffset(9,0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local button = Create("TextButton", {
        Size = UDim2.fromOffset(42,23),
        Position = UDim2.new(1,-49,0.5,-11),
        BackgroundColor3 = state and Theme.Purple or Color3.fromRGB(65,62,78),
        Text = state and "ON" or "OFF",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, row)
    Round(button,6)

    button.Activated:Connect(function()
        state = not state
        State[key] = state
        button.Text = state and "ON" or "OFF"
        button.BackgroundColor3 = state and Theme.Purple or Color3.fromRGB(65,62,78)
        if onChange then onChange(state) end
    end)
end

function N.Slider(name, key, minimum, maximum, onChange)
    if maximum <= minimum then maximum = minimum + 1 end
    local current = math.clamp(tonumber(State[key]) or minimum, minimum, maximum)

    local valueLabel = N.Label(name .. ": " .. current, 11, Theme.Muted, 23)

    local holder = Create("Frame", {
        Size = UDim2.new(1,-3,0,24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, N.Content)

    local bar = Create("Frame", {
        Size = UDim2.new(1,0,0,8),
        Position = UDim2.new(0,0,0.5,-4),
        BackgroundColor3 = Theme.Button,
        BorderSizePixel = 0
    }, holder)
    Round(bar,4)

    local percent0 = math.clamp((current-minimum)/(maximum-minimum),0,1)

    local fill = Create("Frame", {
        Size = UDim2.new(percent0,0,1,0),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0
    }, bar)
    Round(fill,4)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(12,12),
        Position = UDim2.new(percent0,0,0.5,0),
        AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0
    }, bar)
    Round(knob,10)

    local function Update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
            0, 1
        )
        current = math.floor(minimum + percent*(maximum-minimum) + 0.5)
        State[key] = current
        fill.Size = UDim2.new(percent,0,1,0)
        knob.Position = UDim2.new(percent,0,0.5,0)
        valueLabel.Text = name .. ": " .. current
        if onChange then onChange(current) end
    end

    local active = false
    N.track(holder.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = true
            Update(input)
        end
    end))
    N.track(UIS.InputChanged:Connect(function(input)
        if active and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            Update(input)
        end
    end))
    N.track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = false
        end
    end))
end

function N.Dropdown(name, key, options, onChange)
    N.Label(name, 11, Theme.Muted, 23)

    local index = 1
    for i, v in ipairs(options) do
        if v == State[key] then index = i; break end
    end
    State[key] = options[index]

    local button = Create("TextButton", {
        Size = UDim2.new(1,-3,0,36),
        BackgroundColor3 = Theme.Panel,
        Text = options[index] .. "  ▼",
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 11
    }, N.Content)
    Round(button,7)

    button.Activated:Connect(function()
        index = index % #options + 1
        State[key] = options[index]
        button.Text = options[index] .. "  ▼"
        if onChange then onChange(options[index]) end
    end)
end