-- NOVA/navigation.lua — sidebar navigation
local N = getgenv().NOVA
local Theme = N.Theme

local categories = {
    {"AIM", "Aim"},
    {"ESP", "ESP"},
    {"FOV", "FOV"},
    {"FPS", "FPS"},
    {"SET", "Settings"},
}

local selectedButton

for index, item in ipairs(categories) do
    local button = N.Create("TextButton", {
        Name = item[2] .. "Tab",
        Size = UDim2.new(1, 0, 0, 54),
        LayoutOrder = index,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = item[1],
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
    }, N.Sidebar)
    N.Round(button, 9)

    local marker = N.Create("Frame", {
        Name = "ActiveMarker",
        Size = UDim2.new(0, 4, 0, 26),
        Position = UDim2.new(0, 0, 0.5, -13),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
        Visible = false,
    }, button)
    N.Round(marker, 3)

    button.Activated:Connect(function()
        if selectedButton then
            selectedButton.BackgroundColor3 = Theme.Panel
            selectedButton.TextColor3 = Theme.Muted
            local oldMarker = selectedButton:FindFirstChild("ActiveMarker")
            if oldMarker then oldMarker.Visible = false end
        end

        selectedButton = button
        button.BackgroundColor3 = Theme.Button
        button.TextColor3 = Theme.White
        marker.Visible = true
        N.render(item[2])
    end)

    if index == 1 then
        selectedButton = button
        button.BackgroundColor3 = Theme.Button
        button.TextColor3 = Theme.White
        marker.Visible = true
    end
end

N.render("Aim")
