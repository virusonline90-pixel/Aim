-- NOVA/navigation.lua — botões da sidebar + tela inicial
local N     = getgenv().NOVA
local Theme = N.Theme

local categories = {
    {"AIM","Aim"},
    {"ESP","ESP"},
    {"FOV","FOV"},
    {"FPS","FPS"},
    {"SET","Settings"},
}

N.selectedButton = nil

for i, item in ipairs(categories) do
    local button = N.Create("TextButton",{
        Size = UDim2.new(1,-12,0,40),
        LayoutOrder = i,
        BackgroundColor3 = Theme.Button,
        Text = item[1],
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, N.Sidebar)
    N.Round(button,7)

    button.Activated:Connect(function()
        if N.selectedButton then
            N.selectedButton.BackgroundColor3 = Theme.Button
        end
        N.selectedButton = button
        button.BackgroundColor3 = Color3.fromRGB(85,61,130)
        N.render(item[2])
    end)

    if not N.selectedButton then
        N.selectedButton = button
        button.BackgroundColor3 = Color3.fromRGB(85,61,130)
    end
end

N.render("Aim")
