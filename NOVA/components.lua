-- NOVA/components.lua — controles touch-friendly redesenhados
local UIS = game:GetService("UserInputService")
local N   = getgenv().NOVA
local Theme, State = N.Theme, N.State
local Create, Round, Stroke = N.Create, N.Round, N.Stroke

local function track(signal, callback)
    local conn = signal:Connect(callback)
    if N.trackUI then return N.trackUI(conn) end
    return N.track(conn)
end

-- ─────────────────────────────────────────────────────────────
-- Limpeza de conteúdo
-- ─────────────────────────────────────────────────────────────
function N.ClearContent()
    N.contentOrder = 0
    N.aimStatsLabel = nil
    if N.clearUI then N.clearUI() end
    if N.ResetLayout then N.ResetLayout(N.Content) end
    for _, child in ipairs(N.Content:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

-- ─────────────────────────────────────────────────────────────
-- Label
-- ─────────────────────────────────────────────────────────────
function N.Label(text, size, color, height, parent)
    return Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent or N.Content)
end

-- ─────────────────────────────────────────────────────────────
-- Card (agrupador visual)
-- ─────────────────────────────────────────────────────────────
function N.Card(title)
    local card = Create("Frame", {
        Name = "Card_" .. tostring(title or ""),
        Size = UDim2.new(1, -3, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    }, N.Content)
    Round(card, 10)
    Stroke(card, Theme.Outline, 1, 0.5)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, card)

    Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)

    if title and title ~= "" then
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.Muted,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
    end

    return card
end

-- ─────────────────────────────────────────────────────────────
-- Toggle
-- ─────────────────────────────────────────────────────────────
function N.Toggle(name, key, onChange, parent)
    parent = parent or N.Content
    local enabled = State[key] == true

    local row = Create("TextButton", {
        Name = "Toggle_" .. key,
        Size = UDim2.new(1, -3, 0, 44),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    Round(row, 8)

    Create("TextLabel", {
        Size = UDim2.new(1, -76, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Active = false,
    }, row)

    local trackFrame = Create("Frame", {
        Size = UDim2.fromOffset(42, 23),
        Position = UDim2.new(1, -56, 0.5, -11.5),
        BackgroundColor3 = enabled and Theme.Accent or Theme.Button,
        BorderSizePixel = 0,
    }, row)
    Round(trackFrame, 12)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = enabled and UDim2.new(1, -20, 0.5, -8.5) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
    }, trackFrame)
    Round(knob, 9)

    row.Activated:Connect(function()
        enabled = not enabled
        State[key] = enabled
        N.tween(trackFrame, { BackgroundColor3 = enabled and Theme.Accent or Theme.Button }, 0.18)
        N.tween(knob, {
            Position = enabled and UDim2.new(1, -20, 0.5, -8.5) or UDim2.fromOffset(3, 3)
        }, 0.18, Enum.EasingStyle.Back)
        if onChange then
            local ok, err = pcall(onChange, enabled)
            if not ok then warn("[NOVA] Toggle callback " .. key .. ": " .. tostring(err)) end
        end
    end)

    return row
end

-- ─────────────────────────────────────────────────────────────
-- Slider
-- ─────────────────────────────────────────────────────────────
function N.Slider(name, key, minimum, maximum, onChange, parent)
    parent = parent or N.Content
    minimum = tonumber(minimum) or 0
    maximum = tonumber(maximum) or (minimum + 1)
    if maximum <= minimum then maximum = minimum + 1 end

    local current = math.clamp(tonumber(State[key]) or minimum, minimum, maximum)

    local header = Create("Frame", {
        Size = UDim2.new(1, -3, 0, 22),
        BackgroundTransparency = 1,
    }, parent)

    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    local valueLabel = Create("TextLabel", {
        Size = UDim2.fromOffset(54, 22),
        Position = UDim2.new(1, -54, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(current),
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, header)

    local holder = Create("TextButton", {
        Name = "Slider_" .. key,
        Size = UDim2.new(1, -3, 0, 34),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, parent)

    local bar = Create("Frame", {
        Size = UDim2.new(1, -10, 0, 4),
        Position = UDim2.new(0, 5, 0.5, -2),
        BackgroundColor3 = Theme.Button,
        BorderSizePixel = 0,
    }, holder)
    Round(bar, 2)

    local initialPercent = math.clamp((current - minimum) / (maximum - minimum), 0, 1)

    local fill = Create("Frame", {
        Size = UDim2.new(initialPercent, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
    }, bar)
    Round(fill, 2)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(initialPercent, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
    }, bar)
    Round(knob, 7)

    local function updateFromX(x)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local percent = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        local nextValue = math.floor(minimum + percent * (maximum - minimum) + 0.5)
        if nextValue == current then return end
        current = nextValue
        State[key] = current
        -- Atualização direta: evita criar 2 tweens a cada movimento do dedo.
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

-- ─────────────────────────────────────────────────────────────
-- Dropdown
-- ─────────────────────────────────────────────────────────────
local activePopup
local function closePopup()
    if activePopup then
        activePopup:Destroy()
        activePopup = nil
    end
end

function N.Dropdown(name, key, options, onChange, parent)
    parent = parent or N.Content
    if type(options) ~= "table" or #options == 0 then return end

    N.Label(name, 10, Theme.Muted, 20, parent)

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
        Size = UDim2.new(1, -3, 0, 40),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    Round(button, 8)

    local valueLabel = Create("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = tostring(selected),
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)

    Create("TextLabel", {
        Size = UDim2.fromOffset(28, 40),
        Position = UDim2.new(1, -32, 0, 0),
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
            ZIndex = 50,
        }, N.gui)
        activePopup = overlay
        overlay.Activated:Connect(closePopup)

        local maxHeight = math.min(#options * 38 + 10, 220)
        local popupWidth = math.max(160, button.AbsoluteSize.X)
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(400, 700)
        local x = math.clamp(button.AbsolutePosition.X, 6,
            math.max(6, viewport.X - popupWidth - 6))
        local y = button.AbsolutePosition.Y + button.AbsoluteSize.Y + 4
        if y + maxHeight > viewport.Y - 8 then
            y = math.max(8, button.AbsolutePosition.Y - maxHeight - 4)
        end

        local popup = Create("Frame", {
            Name = "DropdownPopup",
            Size = UDim2.fromOffset(popupWidth, 0),
            Position = UDim2.fromOffset(x, y),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            ZIndex = 51,
            ClipsDescendants = true,
        }, overlay)
        Round(popup, 10)
        Stroke(popup, Theme.Outline, 1, 0.4)

        N.tween(popup, { Size = UDim2.fromOffset(popupWidth, maxHeight) }, 0.18)

        local list = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 52,
        }, popup)

        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
        }, list)

        Create("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, list)

        for index, option in ipairs(options) do
            local isSelected = option == selected
            local item = Create("TextButton", {
                Name = "Option_" .. tostring(index),
                Size = UDim2.new(1, -2, 0, 32),
                LayoutOrder = index,
                BackgroundColor3 = isSelected and Theme.Button or Theme.Panel,
                BorderSizePixel = 0,
                Text = tostring(option),
                TextColor3 = isSelected and Theme.Accent or Theme.Text,
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                ZIndex = 53,
                AutoButtonColor = false,
            }, list)
            Round(item, 6)

            track(item.MouseEnter, function()
                if not isSelected then
                    N.tween(item, { BackgroundColor3 = Theme.Surface }, 0.12)
                end
            end)
            track(item.MouseLeave, function()
                if not isSelected then
                    N.tween(item, { BackgroundColor3 = Theme.Panel }, 0.12)
                end
            end)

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

-- ─────────────────────────────────────────────────────────────
-- Segmented control
-- ─────────────────────────────────────────────────────────────
function N.Segmented(name, key, options, labels, onChange, parent)
    parent = parent or N.Content
    if type(options) ~= "table" or #options == 0 then return end

    N.Label(name, 10, Theme.Muted, 20, parent)

    local holder = Create("Frame", {
        Name = "Segmented_" .. key,
        Size = UDim2.new(1, -3, 0, 42),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    }, parent)
    Round(holder, 8)

    Create("UIListLayout", {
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
            N.tween(item, {
                BackgroundColor3 = active and Theme.Accent or Theme.Button,
            }, 0.16)
            item.TextColor3 = Theme.Text
        end
    end

    for index, option in ipairs(options) do
        local item = Create("TextButton", {
            Name = "Segment_" .. tostring(index),
            Size = UDim2.new(1 / #options, -7, 1, -8),
            LayoutOrder = index,
            BackgroundColor3 = State[key] == option and Theme.Accent or Theme.Button,
            BorderSizePixel = 0,
            Text = labels and labels[index] or tostring(option),
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
        }, holder)
        Round(item, 6)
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