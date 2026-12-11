-- NOVA/fps.lua — monitor de FPS
local N = getgenv().NOVA
local State = N.State
local Theme = N.Theme

local frames, accum, currentFps, lastDt = 0, 0, 60, 1 / 60

N.fps = {
    update = function(dt)
        frames = frames + 1
        accum = accum + dt
        lastDt = dt

        if accum >= 0.5 then
            currentFps = math.max(1, math.floor(frames / accum + 0.5))
            frames, accum = 0, 0

            if N.fpsLabel then
                N.fpsLabel.Text = currentFps .. " FPS"
            end
            if N.ftLabel then
                N.ftLabel.Text = string.format("%.1f ms", lastDt * 1000)
            end
            if State.perfGraph and N.perfBar then
                local pct = math.clamp(currentFps / 120, 0, 1)
                N.perfBar.Size = UDim2.new(pct, 0, 0, 3)
                N.perfBar.BackgroundColor3 = currentFps >= 45 and Theme.Success
                    or currentFps >= 25 and Color3.fromRGB(220, 180, 60)
                    or Color3.fromRGB(220, 80, 80)
            end
        end

        -- Só escreve quando muda (evita 3 propriedades por frame).
        if N.fpsFrame and N.fpsFrame.Visible ~= State.fpsCounter then
            N.fpsFrame.Visible = State.fpsCounter
        end
        if N.ftLabel and N.ftLabel.Visible ~= State.frameTime then
            N.ftLabel.Visible = State.frameTime
        end
        if N.perfBar and N.perfBar.Visible ~= State.perfGraph then
            N.perfBar.Visible = State.perfGraph
        end
    end,
}