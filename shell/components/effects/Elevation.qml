import QtQuick
import QtQuick.Effects
import qs.components
import qs.services

Item {
    id: root

    property int level
    property real dp: [0, 1, 3, 6, 8, 12][level]

    // Kept for callers that declare per-corner radii; the MultiEffect shadow uses one radius.
    property real topLeftRadius: -1
    property real topRightRadius: -1
    property real bottomLeftRadius: -1
    property real bottomRightRadius: -1

    property real radius: 0
    property color color: level === 0 ? "transparent" : Qt.alpha(Colours.palette.m3shadow, 0.7)

    // Qt 6.8 fallback for RectangularShadow (added in Qt 6.9): a MultiEffect casts the
    // blurred shadow of a hidden, rounded Rectangle that matches the item outline.
    readonly property real blurPx: (dp * 5) ** 0.7
    readonly property real spread: -dp * 0.3 + (dp * 0.1) ** 2
    readonly property real pad: Math.max(1, blurPx * 2 + Math.abs(dp / 2) + Math.abs(spread))

    Rectangle {
        id: shadower

        x: root.pad
        y: root.pad
        width: root.width
        height: root.height
        radius: root.radius
        color: "black"
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        x: 0
        y: 0
        width: root.width + 2 * root.pad
        height: root.height + 2 * root.pad
        source: shadower
        visible: root.level > 0 && root.width > 0 && root.height > 0
        autoPaddingEnabled: false
        shadowEnabled: true
        shadowColor: root.color
        blurMax: 64
        shadowBlur: Math.min(1, root.blurPx / 64)
        shadowVerticalOffset: root.dp / 2
        shadowHorizontalOffset: 0
        shadowScale: 1 + (2 * root.spread) / Math.max(1, Math.min(root.width, root.height))
    }

    Behavior on dp {
        Anim {
            type: Anim.SlowEffects
        }
    }
}
