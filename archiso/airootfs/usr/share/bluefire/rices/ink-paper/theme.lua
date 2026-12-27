-- Managed by Blue Fire Theme Hub (ink-paper)
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 1,
        col = {
            active_border = { colors = {"rgba(e8dfd1ee)", "rgba(c8b8a2dd)"}, angle = 45 },
            inactive_border = "rgba(4a464088)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        active_opacity = 0.98,
        inactive_opacity = 0.93,
        blur = {
            enabled = true,
            size = 4,
            passes = 1,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 10,
            render_power = 3,
            color = "rgba(12111066)",
        },
    },
    animations = {
        enabled = true,
    },
})

hl.curve("bfcurve", { type = "bezier", points = { {0.2, 1.0}, {0.3, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
