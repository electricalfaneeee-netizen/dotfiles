pragma Singleton

import Quickshell
import QtQuick

Singleton {
    // --- Material You Surface Hierarchy ---
    readonly property color background:            "{{ colors.background.default.hex }}"
    readonly property color surfaceDim:            "{{ colors.surface_dim.default.hex }}"
    readonly property color surfaceContainerLow:   "{{ colors.surface_container_low.default.hex }}"
    readonly property color surfaceContainer:      "{{ colors.surface_container.default.hex }}"
    readonly property color surfaceContainerHigh:  "{{ colors.surface_container_high.default.hex }}"

    // --- Primary ---
    readonly property color primary:               "{{ colors.primary.default.hex }}"
    readonly property color textOnPrimary:         "{{ colors.on_primary.default.hex }}"
    readonly property color primaryContainer:      "{{ colors.primary_container.default.hex }}"
    readonly property color textOnPrimaryContainer:"{{ colors.on_primary_container.default.hex }}"

    // --- Secondary & Error ---
    readonly property color secondary:             "{{ colors.secondary.default.hex }}"
    readonly property color secondaryContainer:    "{{ colors.secondary_container.default.hex }}"
    readonly property color error:                 "{{ colors.error.default.hex }}"

    // --- Tertiary ---
    readonly property color tertiary:              "{{ colors.tertiary.default.hex }}"
    readonly property color textOnTertiary:        "{{ colors.on_tertiary.default.hex }}"
    readonly property color tertiaryContainer:     "{{ colors.tertiary_container.default.hex }}"
    readonly property color textOnTertiaryContainer:"{{ colors.on_tertiary_container.default.hex }}"

    // --- Typography & Outlines ---
    readonly property color onSurface:             "{{ colors.on_surface.default.hex }}"
    readonly property color onSurfaceVariant:      "{{ colors.on_surface_variant.default.hex }}"
    readonly property color outline:               "{{ colors.outline.default.hex }}"
    readonly property color outlineVariant:        "{{ colors.outline_variant.default.hex }}"

    readonly property string fontFamily:           "Inter"
}

