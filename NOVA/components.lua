-- NOVA/components.lua — compact mobile controls
local UIS = game:GetService("UserInputService")

local N = getgenv().NOVA
local Theme = N.Theme
local State = N.State
local Create = N.Create
local Round = N.Round

local function connect(signal, callback)
    return N.track(signal:Connect(callback))
end

function N.ClearContent()
    N.contentOrder = 0
    for _, child in ipairs(N.Content:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

function N.Label(text, size, color, height)
    return Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = size or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, N.Content)
end

function N.Toggle(name, key, onChange)
    local state = State[key] == true
    local row = Create("TextButton", {
        Size = UDim2.new(1, -2, 0, State.compact and 38 or 42),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)
    Round(row, 7)

    Create("TextLabel", {
        Size = UDim2.new(1, -68, 1, 0),
        Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local switch = Create("Frame", {
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -51, 0.5, -11),
        BackgroundColor3 = state and Theme.Purple or Theme.Button,
        BorderSizePixel = 0,
    }, row)
    Round(switch, 11)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
    }, switch)
    Round(knob, 9)

    row.Activated:Connect(function()
        state = not state
        State[key] = state
        switch.BackgroundColor3 = state and Theme.Purple or Theme.Button
        knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2)
        if onChange then onChange(state) end
    end)
end

function N.Slider(name, key, minimum, maximum, onChange)
    if maximum <= minimum then maximum = minimum + 1 end
    local current = math.clamp(tonumber(State[key]) or minimum, minimum, maximum)

    local header = Create("Frame", {
        Size = UDim2.new(1, -2, 0, 22),
        BackgroundTransparency = 1,
    }, N.Content)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    local valueLabel = Create("TextLabel", {
        Size = UDim2.fromOffset(52, 22),
        Position = UDim2.new(1, -52, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(current),
        TextColor3 = Theme.Purple,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, header)

    local holder = Create("TextButton", {
        Size = UDim2.new(1, -2, 0, State.compact and 32 or 36),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)

    local bar = Create("Frame", {
        Size = UDim2.new(1, -8, 0, 4),
        Position = UDim2.new(0, 4, 0.5, -2),
        BackgroundColor3 = Theme.Button,
        BorderSizePixel = 0,
    }, holder)
    Round(bar, 2)

    local percent = math.clamp((current - minimum) / (maximum - minimum), 0, 1)
    local fill = Create("Frame", {
        Size = UDim2.new(percent, 0, 1, 0),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
    }, bar)
    Round(fill, 2)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(percent, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
    }, bar)
    Round(knob, 7)

    local function update(input)
        local p = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
            0, 1
        )
        local nextValue = math.floor(minimum + p * (maximum - minimum) + 0.5)
        if nextValue == current then return end
        current = nextValue
        State[key] = current
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        valueLabel.Text = tostring(current)
        if onChange then onChange(current) end
    end

    local active = false
    connect(holder.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = true
            update(input)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if active and (input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement) then
            update(input)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = false
        end
    end)
end

local activePopup

local function closePopup()
    if activePopup then
        activePopup:Destroy()
        activePopup = nil
    end
end

function N.Dropdown(name, key, options, onChange)
    N.Label(name, 10, Theme.Muted, 19)

    local selected = State[key]
    local found = false
    for _, option in ipairs(options) do
        if option == selected then found = true break end
    end
    if not found then
        selected = options[1]
        State[key] = selected
    end

    local button = Create("TextButton", {
        Size = UDim2.new(1, -2, 0, State.compact and 36 or 40),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)
    Round(button, 7)

    local valueText = Create("TextLabel", {
        Size = UDim2.new(1, -34, 1, 0),
        Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1,
        Text = tostring(selected),
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)

    Create("TextLabel", {
        Size = UDim2.fromOffset(24, 40),
        Position = UDim2.new(1, -28, 0, 0),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
    }, button)

    button.Activated:Connect(function()
        closePopup()
        local overlay = Create("TextButton", {
            Name = "DropdownOverlay",
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromScale(0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 40,
        }, N.gui)
        activePopup = overlay
        overlay.Activated:Connect(closePopup)

        local popup = Create("Frame", {
            Name = "DropdownPopup",
            Size = UDim2.new(0, math.max(150, button.AbsoluteSize.X), 0, math.min(#options * 38 + 8, 190)),
            Position = UDim2.fromOffset(button.AbsolutePosition.X, button.AbsolutePosition.Y + button.AbsoluteSize.Y + 4),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            ZIndex = 41,
            ClipsDescendants = true,
        }, overlay)
        Round(popup, 8)

        local list = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Purple,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 42,
        }, popup)
        Create("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, list)
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
        }, list)

        for index, option in ipairs(options) do
            local item = Create("TextButton", {
                Size = UDim2.new(1, -2, 0, 34),
                LayoutOrder = index,
                BackgroundColor3 = option == selected and Theme.Button or Theme.Panel,
                BorderSizePixel = 0,
                Text = tostring(option),
                TextColor3 = option == selected and Theme.Purple or Theme.White,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                ZIndex = 43,
            }, list)
            Round(item, 5)
            item.Activated:Connect(function()
                selected = option
                State[key] = option
                valueText.Text = tostring(option)
                closePopup()
                if onChange then onChange(option) end
            end)
        end

        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if vp and popup.AbsolutePosition.Y + popup.AbsoluteSize.Y > vp.Y - 8 then
            popup.Position = UDim2.fromOffset(
                button.AbsolutePosition.X,
                math.max(8, button.AbsolutePosition.Y - popup.AbsoluteSize.Y - 4)
            )
        end
    end)
end

function N.Segmented(name, key, options, labels, onChange)
    N.Label(name, 10, Theme.Muted, 19)
    local current = State[key]
    local holder = Create("Frame", {
        Size = UDim2.new(1, -2, 0, 38),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    }, N.Content)
    Round(holder, 7)

    local layout = Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
    }, holder)

    for index, option in ipairs(options) do
        local active = current == option
        local item = Create("TextButton", {
            Size = UDim2.new(1 / #options, -3, 1, -6),
            Position = UDim2.fromOffset(0, 3),
            LayoutOrder = index,
            BackgroundColor3 = active and Theme.Purple or Theme.Panel,
            BorderSizePixel = 0,
            Text = labels and labels[index] or tostring(option),
            TextColor3 = Theme.White,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            AutoButtonColor = false,
        }, holder)
        Round(item, 5)
        item.Activated:Connect(function()
            State[key] = option
            for i, child in ipairs(holder:GetChildren()) do
                if child:IsA("TextButton") then
                    local isActive = i == index + 1
                    child.BackgroundColor3 = isActive and Theme.Purple or Theme.Panel
                end
            end
            if onChange then onChange(option) end
        end)
    end
end
