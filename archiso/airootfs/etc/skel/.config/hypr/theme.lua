-- Default Blue Fire OS Theme (managed live by bluefire-theme-hub)
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(007AFFee)", "rgba(38bdf8ee)"}, angle = 45 },
            inactive_border = "rgba(334155aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        active_opacity = 0.98,
        inactive_opacity = 0.94,
        blur = {
            enabled = true,
            size = 6,
            passes = 2,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 14,
            render_power = 3,
            color = "rgba(0f172a88)",
        },
    },
    animations = {
        enabled = true,
    },
})

hl.curve("bfcurve", { type = "bezier", points = { {0.25, 1.0}, {0.5, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
