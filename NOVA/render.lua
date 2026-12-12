-- NOVA/render.lua — category content
local N     = getgenv().NOVA
local Theme = N.Theme

function N.render(category)
    N.currentCategory = category
    N.ClearContent()

    if category == "Aim" then
        N.Label("AIM", 16, Theme.Text, 30)

        local card = N.Card("SILENT AIM")
        N.Toggle("Silent Aim", "silentAim", nil, card)
        N.Toggle("Hitbox Aim (M1)", "hitboxAim", nil, card)
        N.Toggle("Camera Snap (skills)", "cameraSnap", nil, card)
        N.Slider("Snap Strength", "snapStrength", 10, 100, nil, card)
        N.Toggle("Team Check", "teamCheck", nil, card)
        N.Toggle("Wall Check", "wallCheck", nil, card)
        N.Toggle("FOV Check", "fovCheck", nil, card)
        N.Toggle("Predictive", "predictive", nil, card)
        N.Toggle("Target NPCs", "targetNpcs", nil, card)

        local card2 = N.Card("TARGET PART")
        N.Dropdown("TARGET PART", "targetPart",
            { "Head", "HumanoidRootPart", "UpperTorso", "Torso" }, nil, card2)
        N.Segmented("PRIORITY", "aimPriority",
            { "Center", "Distance", "Health" },
            { "CENTER", "DIST", "HEALTH" }, nil, card2)

        local card3 = N.Card("ADVANCED")
        N.Slider("Target Lock (frames)", "targetLock", 0, 60, nil, card3)
        N.Slider("Max Distance (0 = off)", "maxDistance", 0, 2000, nil, card3)
        N.Slider("Prediction Time (ms)", "predictionTime", 0, 500, nil, card3)
        N.Toggle("Mouse Hook (heavy)", "aimMouseHook", nil, card3)
        N.Label("Light = raycast only. Se a mira nao funcionar, veja DIAGNOSTICS.", 9, Theme.Muted, 26, card3)

        local cardDiag = N.Card("DIAGNOSTICS")
        N.aimStatsLabel = N.Label("Ray 0 | Mouse 0 | Hitbox 0", 9, Theme.Muted, 20, cardDiag)
        N.Label("Ray → guns. Hitbox → M1. Camera Snap → skills de fruta.", 8, Theme.Muted, 28, cardDiag)

        local btn = N.Create("TextButton", {
            Size = UDim2.new(1, -3, 0, 34),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Text = "Reinstalar hooks",
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
        }, cardDiag)
        N.Round(btn, 8)
        btn.Activated:Connect(function()
            if N.aim and N.aim.resetHooks then
                N.aim.resetHooks()
                if N.aimStatsLabel then
                    N.aimStatsLabel.Text = "hooks reinstalados"
                end
            end
        end)

    elseif category == "ESP" then
        N.Label("ESP", 16, Theme.Text, 30)
        local card = N.Card("VISUALS")
        N.Toggle("Player ESP", "playerEsp", nil, card)
        N.Toggle("Name ESP", "nameEsp", nil, card)
        N.Toggle("Box ESP", "boxEsp", nil, card)
        N.Toggle("Health ESP", "healthEsp", nil, card)
        N.Toggle("Distance ESP", "distanceEsp", nil, card)
        N.Toggle("Tracer ESP", "tracerEsp", nil, card)

    elseif category == "FOV" then
        N.Label("FIELD OF VIEW", 16, Theme.Text, 30)
        local card = N.Card("FOV SETTINGS")
        N.Toggle("Show FOV Circle", "showFov", nil, card)
        N.Slider("FOV Size", "fovSize", 50, 800, nil, card)
        N.Slider("Transparency", "fovTransparency", 0, 100, nil, card)
        N.Dropdown("FOV COLOR", "fovColor", { "Purple", "White", "Red", "Blue", "Green" }, nil, card)

    elseif category == "FPS" then
        N.Label("PERFORMANCE", 16, Theme.Text, 30)
        local card = N.Card("MONITOR")
        N.Toggle("FPS Counter", "fpsCounter", nil, card)
        N.Toggle("Performance Graph", "perfGraph", nil, card)
        N.Toggle("Frame Time", "frameTime", nil, card)
        N.Segmented("COUNTER POSITION", "fpsPosition",
            { "Top Left", "Top Right", "Bottom Left", "Bottom Right" },
            { "TOP LEFT", "TOP RIGHT", "BOTTOM LEFT", "BOTTOM RIGHT" },
            function(value) N.positionFps(value) end, card)

    elseif category == "Settings" then
        N.Label("SETTINGS", 16, Theme.Text, 30)
        local card = N.Card("INTERFACE")
        N.Toggle("Floating Button", "floatingButton", function() N.applyFloating() end, card)
        N.Toggle("Compact Mode", "compact", function() N.applyCompact() end, card)
        N.Dropdown("THEME PRESET", "theme", { "Purple Dark", "Blue Dark", "Red Dark" },
            function(value) N.applyTheme(value) end, card)

        N.Label("NOVA • MOBILE PANEL", 9, Theme.Muted, 24)
    end

    N.Content.CanvasPosition = Vector2.new(0, 0)
end