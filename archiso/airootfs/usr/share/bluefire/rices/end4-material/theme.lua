-- Managed by Blue Fire Theme Hub (end4-material)
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(a8c7faee)", "rgba(c4eed0ee)"}, angle = 45 },
            inactive_border = "rgba(44474677)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 18,
        active_opacity = 0.93,
        inactive_opacity = 0.86,
        blur = {
            enabled = true,
            size = 8,
            passes = 3,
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

hl.curve("bfcurve", { type = "bezier", points = { {0.2, 1.15}, {0.4, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
