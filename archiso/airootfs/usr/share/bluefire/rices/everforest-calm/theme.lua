-- Managed by Blue Fire Theme Hub (everforest-calm)
hl.config({
    general = {
        gaps_in = 7,
        gaps_out = 14,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(a7c080ee)", "rgba(83c092ee)"}, angle = 45 },
            inactive_border = "rgba(4f585e88)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 12,
        active_opacity = 0.97,
        inactive_opacity = 0.92,
        blur = {
            enabled = true,
            size = 5,
            passes = 2,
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

hl.curve("bfcurve", { type = "bezier", points = { {0.25, 1.0}, {0.5, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
