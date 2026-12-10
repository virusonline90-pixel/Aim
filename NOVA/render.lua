-- NOVA/render.lua — compact category layouts
local N = getgenv().NOVA
local Theme = N.Theme

function N.render(category)
    N.ClearContent()

    if category == "Aim" then
        N.Label("AIM", 11, Theme.Purple, 24)
        N.Toggle("Silent Aim", "silentAim")
        N.Toggle("Team Check", "teamCheck")
        N.Toggle("Wall Check", "wallCheck")
        N.Toggle("Predictive", "predictive")
        N.Toggle("Target NPCs", "targetNpcs")
        N.Dropdown("TARGET PART", "targetPart", {
            "Head", "HumanoidRootPart", "UpperTorso", "Torso"
        })
        N.Segmented("PRIORITY", "aimPriority", {
            "Center", "Distance", "Health"
        }, {"CENTER", "DIST", "HEALTH"})
        N.Slider("Target Lock (frames)", "targetLock", 0, 60)
        N.Slider("Max Distance (0 = off)", "maxDistance", 0, 2000)

    elseif category == "ESP" then
        N.Label("ESP", 11, Theme.Purple, 24)
        N.Toggle("Player ESP", "playerEsp")
        N.Toggle("Name ESP", "nameEsp")
        N.Toggle("Box ESP", "boxEsp")
        N.Toggle("Health ESP", "healthEsp")
        N.Toggle("Distance ESP", "distanceEsp")
        N.Toggle("Tracer ESP", "tracerEsp")

    elseif category == "FOV" then
        N.Label("FIELD OF VIEW", 11, Theme.Purple, 24)
        N.Toggle("Show FOV Circle", "showFov")
        N.Slider("FOV Size", "fovSize", 50, 800)
        N.Slider("Transparency", "fovTransparency", 0, 100)
        N.Dropdown("FOV COLOR", "fovColor", {
            "Purple", "White", "Red", "Blue", "Green"
        })

    elseif category == "FPS" then
        N.Label("PERFORMANCE", 11, Theme.Purple, 24)
        N.Toggle("FPS Counter", "fpsCounter")
        N.Toggle("Performance Graph", "perfGraph")
        N.Toggle("Frame Time", "frameTime")
        N.Segmented("COUNTER POSITION", "fpsPosition", {
            "Top Left", "Top Right", "Bottom Left", "Bottom Right"
        }, {"TOP L", "TOP R", "BOT L", "BOT R"}, function(value)
            N.positionFps(value)
        end)

    elseif category == "Settings" then
        N.Label("INTERFACE", 11, Theme.Purple, 24)
        N.Toggle("Compact Interface", "compact", function()
            N.applyCompact()
        end)
        N.Toggle("Floating Button", "floatingButton", function()
            N.applyFloating()
        end)
        N.Dropdown("THEME PRESET", "theme", {
            "Purple Dark", "Blue Dark", "Red Dark"
        }, function(value)
            N.applyTheme(value)
        end)
        N.Label("NOVA  •  MOBILE PANEL", 9, Theme.Muted, 24)
    end

    N.Content.CanvasPosition = Vector2.new(0, 0)
end
