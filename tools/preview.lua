local function output()
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 4 / 3 })
end

hl.config({
    render = { supersample_2x = 2, supersample_filter = 0 },
    -- Nested windows can have arbitrary sizes, not just clean 4:3 divisors.
    debug = { disable_scale_checks = true },
    xwayland = { enabled = false },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    general = { gaps_in = 0, gaps_out = 0, border_size = 0 },
    animations = { enabled = false },
})
output()

local function compare(key, label, mode, filter)
    hl.bind(key, function()
        hl.config({ render = { supersample_2x = mode, supersample_filter = filter } })
        output()
        hl.notification.create({ text = label, duration = 1000 })
    end)
end
compare("1", "Native fractional scaling", 0, 0)
compare("2", "2x / Catmull-Rom", 2, 0)
compare("3", "2x / Lanczos 2", 2, 1)
compare("4", "2x / Mitchell", 2, 2)
hl.bind("Escape", hl.dsp.exit())
-- A host window close removes the nested output. Don't leave a headless session behind.
hl.on("monitor.removed", function(monitor)
    if monitor.name == "WAYLAND-1" then
        hl.dispatch(hl.dsp.exit())
    end
end)
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.on("hyprland.start", function()
    hl.exec_cmd('foot --hold --font=monospace:size=13 cat "$HOME/sample"')
end)
