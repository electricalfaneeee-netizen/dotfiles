------------------------------
------ COMPOSITER RULES ------
------------------------------

hl.layer_rule({
    name = "rofi slide",
    match = {
	namespace = "rofi",
    },
    dim_around = true,
    animation = "slide",
})

hl.layer_rule({
    name = "quickshell-blur",
    match = { namespace = "^(quickshell.*)$" },
    blur = true,
    ignore_alpha = 0.2,
})
