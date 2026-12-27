-- Managed by Blue Fire Theme Hub (hyde-core)
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(7aa2f7ee)", "rgba(7dcfffee)"}, angle = 45 },
            inactive_border = "rgba(1f2335aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 4,
        active_opacity = 0.97,
        inactive_opacity = 0.92,
        blur = {
            enabled = true,
            size = 6,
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

hl.curve("bfcurve", { type = "bezier", points = { {0.16, 1.0}, {0.3, 1.0} } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "bfcurve" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bfcurve", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bfcurve", style = "slide" })
