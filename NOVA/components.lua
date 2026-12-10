-- NOVA/components.lua — touch-friendly controls
local UIS = game:GetService("UserInputService")
local N = getgenv().NOVA
local Theme, State = N.Theme, N.State
local Create, Round = N.Create, N.Round

local function track(signal, callback)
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
        Size = UDim2.new(1, 0, 0, height or 25),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, N.Content)
end

function N.Toggle(name, key, onChange)
    local enabled = State[key] == true
    local row = Create("TextButton", {
        Name = "Toggle_" .. key,
        Size = UDim2.new(1, -3, 0, 48),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)
    Round(row, 9)

    Create("TextLabel", {
        Size = UDim2.new(1, -82, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Active = false,
    }, row)

    local trackFrame = Create("Frame", {
        Size = UDim2.fromOffset(46, 25),
        Position = UDim2.new(1, -60, 0.5, -12.5),
        BackgroundColor3 = enabled and Theme.Purple or Theme.Button,
        BorderSizePixel = 0,
    }, row)
    Round(trackFrame, 13)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(19, 19),
        Position = enabled and UDim2.new(1, -22, 0.5, -9.5) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
    }, trackFrame)
    Round(knob, 10)

    row.Activated:Connect(function()
        enabled = not enabled
        State[key] = enabled
        trackFrame.BackgroundColor3 = enabled and Theme.Purple or Theme.Button
        knob.Position = enabled and UDim2.new(1, -22, 0.5, -9.5) or UDim2.fromOffset(3, 3)
        if onChange then
            local ok, err = pcall(onChange, enabled)
            if not ok then warn("[NOVA] Toggle callback " .. key .. ": " .. tostring(err)) end
        end
    end)
    return row
end

function N.Slider(name, key, minimum, maximum, onChange)
    minimum = tonumber(minimum) or 0
    maximum = tonumber(maximum) or (minimum + 1)
    if maximum <= minimum then maximum = minimum + 1 end

    local current = math.clamp(tonumber(State[key]) or minimum, minimum, maximum)
    local header = Create("Frame", {
        Size = UDim2.new(1, -3, 0, 25),
        BackgroundTransparency = 1,
    }, N.Content)

    Create("TextLabel", {
        Size = UDim2.new(1, -66, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    local valueLabel = Create("TextLabel", {
        Size = UDim2.fromOffset(60, 25),
        Position = UDim2.new(1, -60, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(current),
        TextColor3 = Theme.Purple,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, header)

    local holder = Create("TextButton", {
        Name = "Slider_" .. key,
        Size = UDim2.new(1, -3, 0, 38),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)

    local bar = Create("Frame", {
        Size = UDim2.new(1, -12, 0, 5),
        Position = UDim2.new(0, 6, 0.5, -2.5),
        BackgroundColor3 = Theme.Button,
        BorderSizePixel = 0,
    }, holder)
    Round(bar, 3)

    local initialPercent = math.clamp((current - minimum) / (maximum - minimum), 0, 1)
    local fill = Create("Frame", {
        Size = UDim2.new(initialPercent, 0, 1, 0),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
    }, bar)
    Round(fill, 3)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(initialPercent, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
    }, bar)
    Round(knob, 8)

    local function updateFromX(x)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local percent = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        local nextValue = math.floor(minimum + percent * (maximum - minimum) + 0.5)
        if nextValue == current then return end
        current = nextValue
        State[key] = current
        fill.Size = UDim2.new(percent, 0, 1, 0)
        knob.Position = UDim2.new(percent, 0, 0.5, 0)
        valueLabel.Text = tostring(current)
        if onChange then
            local ok, err = pcall(onChange, current)
            if not ok then warn("[NOVA] Slider callback " .. key .. ": " .. tostring(err)) end
        end
    end

    local activeInput
    local draggingMouse = false

    track(holder.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
            updateFromX(input.Position.X)
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingMouse = true
            updateFromX(input.Position.X)
        end
    end)

    track(UIS.InputChanged, function(input)
        if activeInput and input == activeInput then
            updateFromX(input.Position.X)
        elseif draggingMouse and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(input.Position.X)
        end
    end)

    track(UIS.InputEnded, function(input)
        if activeInput and input == activeInput then activeInput = nil end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then draggingMouse = false end
    end)
    return holder
end

local activePopup

local function closePopup()
    if activePopup then
        activePopup:Destroy()
        activePopup = nil
    end
end

function N.Dropdown(name, key, options, onChange)
    if type(options) ~= "table" or #options == 0 then return end
    N.Label(name, 10, Theme.Muted, 21)

    local selected = State[key]
    local valid = false
    for _, option in ipairs(options) do
        if option == selected then valid = true break end
    end
    if not valid then
        selected = options[1]
        State[key] = selected
    end

    local button = Create("TextButton", {
        Name = "Dropdown_" .. key,
        Size = UDim2.new(1, -3, 0, 44),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, N.Content)
    Round(button, 9)

    local valueLabel = Create("TextLabel", {
        Size = UDim2.new(1, -45, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = tostring(selected),
        TextColor3 = Theme.White,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)

    Create("TextLabel", {
        Size = UDim2.fromOffset(32, 44),
        Position = UDim2.new(1, -38, 0, 0),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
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
            ZIndex = 50,
        }, N.gui)
        activePopup = overlay
        overlay.Activated:Connect(closePopup)

        local maxHeight = math.min(#options * 42 + 12, 250)
        local popupWidth = math.max(170, button.AbsoluteSize.X)
        local x = math.clamp(button.AbsolutePosition.X, 6, math.max(6, workspace.CurrentCamera.ViewportSize.X - popupWidth - 6))
        local y = button.AbsolutePosition.Y + button.AbsoluteSize.Y + 5
        if y + maxHeight > workspace.CurrentCamera.ViewportSize.Y - 8 then
            y = math.max(8, button.AbsolutePosition.Y - maxHeight - 5)
        end

        local popup = Create("Frame", {
            Name = "DropdownPopup",
            Size = UDim2.fromOffset(popupWidth, maxHeight),
            Position = UDim2.fromOffset(x, y),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            ZIndex = 51,
            ClipsDescendants = true,
        }, overlay)
        Round(popup, 10)

        local list = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Purple,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 52,
        }, popup)

        Create("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 5),
        }, list)

        Create("UIListLayout", {
            Padding = UDim.new(0, 3),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, list)

        for index, option in ipairs(options) do
            local isSelected = option == selected
            local item = Create("TextButton", {
                Name = "Option_" .. tostring(index),
                Size = UDim2.new(1, -2, 0, 36),
                LayoutOrder = index,
                BackgroundColor3 = isSelected and Theme.Button or Theme.Panel,
                BorderSizePixel = 0,
                Text = tostring(option),
                TextColor3 = isSelected and Theme.Purple or Theme.White,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                ZIndex = 53,
                AutoButtonColor = true,
            }, list)
            Round(item, 6)
            item.Activated:Connect(function()
                selected = option
                State[key] = option
                valueLabel.Text = tostring(option)
                closePopup()
                if onChange then
                    local ok, err = pcall(onChange, option)
                    if not ok then warn("[NOVA] Dropdown callback " .. key .. ": " .. tostring(err)) end
                end
            end)
        end
    end)
    return button
end

function N.Segmented(name, key, options, labels, onChange)
    if type(options) ~= "table" or #options == 0 then return end
    N.Label(name, 10, Theme.Muted, 21)

    local holder = Create("Frame", {
        Name = "Segmented_" .. key,
        Size = UDim2.new(1, -3, 0, 46),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    }, N.Content)
    Round(holder, 9)

    local layout = Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, holder)

    local buttons = {}
    local function refresh()
        for index, item in ipairs(buttons) do
            local active = State[key] == options[index]
            item.BackgroundColor3 = active and Theme.Purple or Theme.Button
            item.TextColor3 = Theme.White
        end
    end

    for index, option in ipairs(options) do
        local item = Create("TextButton", {
            Name = "Segment_" .. tostring(index),
            Size = UDim2.new(1 / #options, -7, 1, -8),
            LayoutOrder = index,
            BackgroundColor3 = State[key] == option and Theme.Purple or Theme.Button,
            BorderSizePixel = 0,
            Text = labels and labels[index] or tostring(option),
            TextColor3 = Theme.White,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
        }, holder)
        Round(item, 7)
        buttons[index] = item
        item.Activated:Connect(function()
            State[key] = option
            refresh()
            if onChange then
                local ok, err = pcall(onChange, option)
                if not ok then warn("[NOVA] Segmented callback " .. key .. ": " .. tostring(err)) end
            end
        end)
    end
    return holder
end
