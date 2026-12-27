-- Managed by Blue Fire Theme Hub (macos-tahoe)
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(007AFFee)", "rgba(60a5faee)"}, angle = 45 },
            inactive_border = "rgba(64748b66)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 16,
        active_opacity = 0.9,
        inactive_opacity = 0.82,
        blur = {
            enabled = true,
            size = 10,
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

hl.curve("bfcurve", { type = "bezier", points = { {0.18, 0.9}, {0.22, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
