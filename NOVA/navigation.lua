-- NOVA/navigation.lua — compact sidebar navigation
local N = getgenv().NOVA
local Theme = N.Theme

local categories = {
    {"AIM", "Aim"},
    {"ESP", "ESP"},
    {"FOV", "FOV"},
    {"FPS", "FPS"},
    {"SET", "Settings"},
}

local selectedKey
local selectedButton

for index, item in ipairs(categories) do
    local button = N.Create("TextButton", {
        Name = item[2] .. "Tab",
        Size = UDim2.new(1, 0, 0, 44),
        LayoutOrder = index,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Text = item[1],
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
    }, N.Sidebar)
    N.Round(button, 7)

    local marker = N.Create("Frame", {
        Name = "ActiveMarker",
        Size = UDim2.new(0, 3, 0, 20),
        Position = UDim2.new(0, 0, 0.5, -10),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
        Visible = false,
    }, button)
    N.Round(marker, 2)

    button.Activated:Connect(function()
        if selectedButton then
            selectedButton.BackgroundColor3 = Theme.Panel
            selectedButton.TextColor3 = Theme.Muted
            local oldMarker = selectedButton:FindFirstChild("ActiveMarker")
            if oldMarker then oldMarker.Visible = false end
        end
        selectedButton = button
        selectedKey = item[2]
        button.BackgroundColor3 = Theme.Button
        button.TextColor3 = Theme.White
        marker.Visible = true
        N.render(item[2])
    end)

    if index == 1 then
        selectedButton = button
        selectedKey = item[2]
        button.BackgroundColor3 = Theme.Button
        button.TextColor3 = Theme.White
        marker.Visible = true
    end
end

N.render(selectedKey or "Aim")
