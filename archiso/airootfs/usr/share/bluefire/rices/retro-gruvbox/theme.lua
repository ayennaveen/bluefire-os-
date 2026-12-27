-- Managed by Blue Fire Theme Hub (retro-gruvbox)
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(fabd2fee)", "rgba(fe8019ee)"}, angle = 45 },
            inactive_border = "rgba(504945aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 4,
        active_opacity = 0.98,
        inactive_opacity = 0.94,
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 10,
            render_power = 3,
            color = "rgba(1d202188)",
        },
    },
    animations = {
        enabled = true,
    },
})

hl.curve("bfcurve", { type = "bezier", points = { {0.18, 1.0}, {0.3, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
