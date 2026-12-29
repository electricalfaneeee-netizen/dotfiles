local m3 = require("hyprcolors")

------------------------
------ AESTHETICS ------
------------------------


hl.config({
    general = {
        gaps_in = 7,
        gaps_out = 25,
        border_size = 2,
        col = {
            active_border = { colors = { m3.primary_container, m3.primary, m3.tertiary }, angle = 45 },
            inactive_border = m3.outline_variant,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "scrolling",
        snap = { enabled = true },
    },
    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 0.88,
        inactive_opacity = 0.72,
        shadow = {
            enabled = true,
            range = 24,
            render_power = 3,
            color = m3.shadow_hex,
        },
        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            ignore_opacity = true,
            noise = 0.025,
            contrast = 1.15,
            vibrancy = 0.35,
            variant = "acrylic",
            acrylic = {
                aberration = 0.014,
                bulb = 42.0,
                clarity = 0.65,
                refraction = 18.0,
                tint = m3.acrylic_tint_hex,
            },
        },
    },
    animations = { enabled = true },
})

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

