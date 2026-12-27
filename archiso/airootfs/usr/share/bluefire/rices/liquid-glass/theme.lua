-- Managed by Blue Fire Theme Hub (liquid-glass)
hl.config({
    general = {
        gaps_in = 8,
        gaps_out = 14,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(38bdf8ee)", "rgba(818cf8ee)"}, angle = 45 },
            inactive_border = "rgba(56bdf844)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 20,
        active_opacity = 0.88,
        inactive_opacity = 0.8,
        blur = {
            enabled = true,
            size = 12,
            passes = 4,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 16,
            render_power = 3,
            color = "rgba(00000066)",
        },
    },
    animations = {
        enabled = true,
    },
})

hl.curve("bfcurve", { type = "bezier", points = { {0.25, 1.25}, {0.5, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
