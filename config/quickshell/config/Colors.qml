pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property FileView colorsFile: FileView {
        path: Quickshell.shellPath("config/colors.json")
        watchChanges: true
        onFileChanged: root.reload()

        // Catppuccin Mocha defaults
        JsonAdapter {
            id: matugen

            property string primary: "#89b4fa"
            property string textOnPrimary: "#0a2540"
            property string primaryContainer: "#1d3a5f"
            property string textOnPrimaryContainer: "#d7e8ff"

            property string secondary: "#74c7ec"
            property string textOnSecondary: "#0a2540"
            property string secondaryContainer: "#173a4d"
            property string textOnSecondaryContainer: "#d3ecf7"

            property string tertiary: "#b4befe"
            property string textOnTertiary: "#0a2540"
            property string tertiaryContainer: "#2a3752"
            property string textOnTertiaryContainer: "#dde3ff"

            property string error: "#f38ba8"
            property string textOnError: "#2b0d15"
            property string errorContainer: "#4a1d28"
            property string textOnErrorContainer: "#ffdbe4"

            property string background: "#0b1220"
            property string textOnBackground: "#d7e3f4"

            property string surface: "#0b1220"
            property string surfaceDim: "#081019"
            property string surfaceBright: "#1a2740"
            property string surfaceContainerLowest: "#060d18"
            property string surfaceContainerLow: "#101a2b"
            property string surfaceContainer: "#16233a"
            property string surfaceContainerHigh: "#1d2d48"
            property string surfaceContainerHighest: "#27395a"
            property string textOnSurface: "#d7e3f4"
            property string textOnSurfaceVariant: "#a9bcd8"

            property string outline: "#5f7794"
            property string outlineVariant: "#3d5270"

            property string inverseSurface: "#d7e3f4"
            property string inverseOnSurface: "#0b1220"
            property string inversePrimary: "#1e66f5"
        }
    }

    function reload() {
        console.log("reload");
        colorsFile.reload();
    }

    function getColor(key) {
        return matugen[key] ?? "#ff00ff";
    }

    readonly property color primary: getColor("primary")
    readonly property color textOnPrimary: getColor("textOnPrimary")
    readonly property color primaryContainer: getColor("primaryContainer")
    readonly property color textOnPrimaryContainer: getColor("textOnPrimaryContainer")

    readonly property color secondary: getColor("secondary")
    readonly property color textOnSecondary: getColor("textOnSecondary")
    readonly property color secondaryContainer: getColor("secondaryContainer")
    readonly property color textOnSecondaryContainer: getColor("textOnSecondaryContainer")

    readonly property color tertiary: getColor("tertiary")
    readonly property color textOnTertiary: getColor("textOnTertiary")
    readonly property color tertiaryContainer: getColor("tertiaryContainer")
    readonly property color textOnTertiaryContainer: getColor("textOnTertiaryContainer")

    readonly property color error: getColor("error")
    readonly property color textOnError: getColor("textOnError")
    readonly property color errorContainer: getColor("errorContainer")
    readonly property color textOnErrorContainer: getColor("textOnErrorContainer")

    readonly property color background: getColor("background")
    readonly property color textOnBackground: getColor("textOnBackground")

    readonly property color surface: getColor("surface")
    readonly property color surfaceDim: getColor("surfaceDim")
    readonly property color surfaceBright: getColor("surfaceBright")
    readonly property color surfaceContainerLowest: getColor("surfaceContainerLowest")
    readonly property color surfaceContainerLow: getColor("surfaceContainerLow")
    readonly property color surfaceContainer: getColor("surfaceContainer")
    readonly property color surfaceContainerHigh: getColor("surfaceContainerHigh")
    readonly property color surfaceContainerHighest: getColor("surfaceContainerHighest")
    readonly property color textOnSurface: getColor("textOnSurface")
    readonly property color textOnSurfaceVariant: getColor("textOnSurfaceVariant")

    readonly property color outline: getColor("outline")
    readonly property color outlineVariant: getColor("outlineVariant")

    readonly property color inverseSurface: getColor("inverseSurface")
    readonly property color textInverseOnSurface: getColor("inverseOnSurface")
    readonly property color inversePrimary: getColor("inversePrimary")
}
