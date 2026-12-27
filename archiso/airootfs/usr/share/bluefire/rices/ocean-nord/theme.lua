-- Managed by Blue Fire Theme Hub (ocean-nord)
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(88c0d0ee)", "rgba(5e81acee)"}, angle = 45 },
            inactive_border = "rgba(3b4252aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 12,
        active_opacity = 0.96,
        inactive_opacity = 0.9,
        blur = {
            enabled = true,
            size = 8,
            passes = 2,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 16,
            render_power = 3,
            color = "rgba(2e344088)",
        },
    },
    animations = {
        enabled = true,
    },
})

hl.curve("bfcurve", { type = "bezier", points = { {0.22, 1.0}, {0.36, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
