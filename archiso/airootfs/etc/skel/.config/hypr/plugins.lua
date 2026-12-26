-- Windows-style Minimize, Maximize, and Close titlebars via pinned hyprbars plugin
local hyprbars_so = "/usr/lib/hyprland/libhyprbars.so"
local f = io.open(hyprbars_so, "r")
if f then
    f:close()
    pcall(hl.plugin.load, hyprbars_so)
    if hl.plugin and hl.plugin.hyprbars and hl.plugin.hyprbars.add_button then
        pcall(function()
            hl.config({
                plugin = {
                    hyprbars = {
                        bar_height = 26,
                        bar_text_size = 11,
                        bar_padding = 8,
                        bar_button_padding = 6,
                        bar_part_of_window = true,
                        bar_precedence_over_border = true,
                        bar_color = "rgb(1e293b)",
                        ["col.text"] = "rgb(f8fafc)",
                        inactive_button_color = "rgba(64748baa)",
                        on_double_click = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\" })'",
                    },
                },
            })
            hl.plugin.hyprbars.add_button({
                bg_color = "rgb(ff5f56)",
                fg_color = "rgb(ffffff)",
                size = 15,
                icon = "×",
                action = "hyprctl dispatch 'hl.dsp.window.close()'",
            })
            hl.plugin.hyprbars.add_button({
                bg_color = "rgb(ffbd2e)",
                fg_color = "rgb(0f172a)",
                size = 15,
                icon = "□",
                action = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\" })'",
            })
            hl.plugin.hyprbars.add_button({
                bg_color = "rgb(27c93f)",
                fg_color = "rgb(0f172a)",
                size = 15,
                icon = "–",
                action = "hyprctl dispatch 'hl.dsp.window.move({ workspace = \"special:minimized\", follow = false })'",
            })
            hl.window_rule({
                name = "BlueFireNoBarOverlay",
                match = { class = "^(wofi|rofi|waybar)$" },
                ["hyprbars:no_bar"] = true,
            })
        end)
    end
end
