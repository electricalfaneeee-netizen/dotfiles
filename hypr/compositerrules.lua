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
