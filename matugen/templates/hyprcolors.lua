-- Material You (M3) Dynamic Palette
local m3 = {
    background            = "rgba({{colors.background.default.hex_stripped}}f7)",
    surface_container_low = "rgba({{colors.surface_container_low.default.hex_stripped}}f2)",
    surface_container     = "rgba({{colors.surface_container.default.hex_stripped}}f2)",
    primary               = "rgba({{colors.primary.default.hex_stripped}}ff)",
    primary_container     = "rgba({{colors.primary_container.default.hex_stripped}}ff)",
    outline               = "rgba({{colors.outline.default.hex_stripped}}ff)",
    tertiary              = "rgba({{colors.tertiary.default.hex_stripped}}ff)",
    tertiary_container    = "rgba({{colors.tertiary_container.default.hex_stripped}}ff)",
    outline_variant       = "rgba({{colors.outline_variant.default.hex_stripped}}ff)",
    secondary             = "rgba({{colors.secondary.default.hex_stripped}}ff)",
    on_surface            = "rgba({{colors.on_surface.default.hex_stripped}}ff)",
    on_surface_variant    = "rgba({{colors.on_surface_variant.default.hex_stripped}}ff)",

    -- Raw 0xAARRGGBB values for Hyprland shadow & acrylic tint
    shadow_hex            = 0x88{{colors.background.default.hex_stripped}},
    acrylic_tint_hex      = 0x22{{colors.surface_container.default.hex_stripped}},
}

return m3
