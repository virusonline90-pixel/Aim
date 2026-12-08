-- NOVA/render.lua — monta o conteúdo por categoria
local N     = getgenv().NOVA
local Theme = N.Theme

function N.render(category)
    N.ClearContent()

    if category == "Aim" then
        N.Label("AIM SETTINGS",14,Theme.Purple)
        N.Toggle("Silent Aim","silentAim")
        N.Toggle("Team Check","teamCheck")
        N.Toggle("Wall Check","wallCheck")
        N.Toggle("Predictive","predictive")

        N.Label("TARGETING",11,Theme.Muted)
        N.Toggle("Respect FOV Circle","fovMode")
        N.Toggle("Hook Remote","hookRemote")
        N.Toggle("Expand Hitbox","expandHitbox")

        N.Dropdown("TARGET PART","targetPart",{
            "Head","HumanoidRootPart","UpperTorso"
        })
        N.Dropdown("PRIORITY","aimPriority",{
            "Center","Distance","Health"
        })
        N.Slider("Target Lock","targetLock",0,60)
        N.Slider("Max Distance","maxDistance",100,2000)

    elseif category == "ESP" then
        N.Label("ESP SETTINGS",14,Theme.Purple)
        N.Toggle("Player ESP","playerEsp")
        N.Toggle("Name ESP","nameEsp")
        N.Toggle("Box ESP","boxEsp")
        N.Toggle("Health ESP","healthEsp")
        N.Toggle("Distance ESP","distanceEsp")
        N.Toggle("Tracer ESP","tracerEsp")

    elseif category == "FOV" then
        N.Label("FOV SETTINGS",14,Theme.Purple)
        N.Toggle("Show FOV Circle","showFov")
        N.Slider("FOV Size","fovSize",50,800)
        N.Slider("Transparency","fovTransparency",0,100)
        N.Dropdown("FOV COLOR","fovColor",{
            "Purple","White","Red","Blue","Green"
        })

    elseif category == "FPS" then
        N.Label("FPS MONITOR",14,Theme.Purple)
        N.Toggle("FPS Counter","fpsCounter")
        N.Toggle("Performance Graph","perfGraph")
        N.Toggle("Frame Time","frameTime")

        N.Label("COUNTER POSITION",11,Theme.Muted)
        N.Dropdown("Position","fpsPosition",{
            "Top Left","Top Right","Bottom Left","Bottom Right"
        }, function(v) N.positionFps(v) end)

        local preview = N.Create("Frame",{
            Size = UDim2.new(1,-3,0,65),
            BackgroundColor3 = Theme.Panel
        }, N.Content)
        N.Round(preview,8)
        N.Create("TextLabel",{
            Size = UDim2.new(1,0,0,35),
            Position = UDim2.fromOffset(0,5),
            BackgroundTransparency = 1,
            Text = "60 FPS",
            TextColor3 = Theme.Purple,
            Font = Enum.Font.GothamBold,
            TextSize = 24
        }, preview)
        N.Create("TextLabel",{
            Size = UDim2.new(1,0,0,20),
            Position = UDim2.fromOffset(0,39),
            BackgroundTransparency = 1,
            Text = "VISUAL PREVIEW",
            TextColor3 = Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 9
        }, preview)

    elseif category == "Settings" then
        N.Label("INTERFACE SETTINGS",14,Theme.Purple)
        N.Toggle("Compact Interface","compact", function() N.applyCompact() end)
        N.Toggle("Floating Button","floatingButton", function() N.applyFloating() end)
        N.Dropdown("THEME","theme",{
            "Purple Dark","Blue Dark","Red Dark"
        }, function(v) N.applyTheme(v) end)
        N.Label("NOVA UI MOBILE EDITION",11,Theme.Muted)
    end

    N.Content.CanvasPosition = Vector2.new(0,0)
end
