-- NOVA/fps.lua — monitor de FPS
local N     = getgenv().NOVA
local State = N.State
local Theme = N.Theme

local frames, accum, currentFps = 0, 0, 60

N.fps = {
    update = function(dt)
        frames = frames + 1
        accum  = accum + dt
        if accum >= 0.5 then
            currentFps = math.floor(frames / accum + 0.5)
            frames, accum = 0, 0
        end

        N.fpsLabel.Text = currentFps .. " FPS"
        N.ftLabel.Text  = string.format("%.1f ms", dt * 1000)
        N.fpsFrame.Visible = State.fpsCounter
        N.ftLabel.Visible  = State.frameTime
        N.perfBar.Visible  = State.perfGraph

        if State.perfGraph then
            local pct = math.clamp(currentFps / 120, 0, 1)
            N.perfBar.Size = UDim2.new(pct, 0, 0, 4)
            N.perfBar.BackgroundColor3 =
                currentFps >= 45 and Theme.Green
                or currentFps >= 25 and Color3.fromRGB(220,180,60)
                or Color3.fromRGB(220,80,80)
        end
    end,
}