-- NOVA/navigation.lua — sidebar navigation
local N     = getgenv().NOVA
local Theme = N.Theme
local Create, Round, Stroke = N.Create, N.Round, N.Stroke

local categories = {
    {"AIM", "Aim"},
    {"ESP", "ESP"},
    {"FOV", "FOV"},
    {"FPS", "FPS"},
    {"SET", "Settings"},
}

local selectedButton

for index, item in ipairs(categories) do
    local button = Create("TextButton", {
        Name = item[2] .. "Tab",
        Size = UDim2.new(1, 0, 0, 48),
        LayoutOrder = index,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = item[1],
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
    }, N.Sidebar)
    Round(button, 8)

    local marker = Create("Frame", {
        Name = "ActiveMarker",
        Size = UDim2.new(0, 3, 0, 24),
        Position = UDim2.new(0, 0, 0.5, -12),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Visible = false,
    }, button)
    Round(marker, 2)

    button.Activated:Connect(function()
        if selectedButton then
            N.tween(selectedButton, { BackgroundColor3 = Theme.Panel }, 0.16)
            selectedButton.TextColor3 = Theme.Muted
            local oldMarker = selectedButton:FindFirstChild("ActiveMarker")
            if oldMarker then oldMarker.Visible = false end
        end

        selectedButton = button
        N.tween(button, { BackgroundColor3 = Theme.Surface }, 0.16)
        button.TextColor3 = Theme.Text
        marker.Visible = true

        -- Transição suave do conteúdo
        local content = N.Content
        N.tween(content, { BackgroundTransparency = 1 }, 0.1)
        task.wait(0.1)
        N.render(item[2])
        N.tween(content, { BackgroundTransparency = 0 }, 0.18)
    end)

    if index == 1 then
        selectedButton = button
        button.BackgroundColor3 = Theme.Surface
        button.TextColor3 = Theme.Text
        marker.Visible = true
    end
end

N.render("Aim")