pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.Common

// Frosted backdrop for the overlay surfaces: a live blurred render of the
// video stage clipped to the host's rect. The clip is inset just past the
// deepest point of the host's rounded corners so the square edge never
// sticks out. Disabled under software rendering or when Theme.blurLayersActive
// is off; shown=false drops it without waiting for the host to hide.
Item {
    id: root

    required property Item host
    required property Item target
    property bool shown: true

    anchors.fill: host
    anchors.margins: Math.ceil(Theme.cornerRadiusL * 0.3)
    clip: true
    opacity: host.opacity
    visible: host.visible && shown && Theme.blurLayersActive && GraphicsInfo.api !== GraphicsInfo.Software

    // The x/y/w/h reads are the binding dependencies: mapToItem() alone
    // would not re-evaluate when the panel or the stage move or resize.
    // MultiEffect stretches its source to fit, so the effect must sit at
    // the stage's own coordinates for the blur to line up.
    readonly property point targetOffset: {
        const tracked = x + y + width + height + target.x + target.y + target.width + target.height;
        return target.mapToItem(root, 0, 0);
    }

    MultiEffect {
        x: root.targetOffset.x
        y: root.targetOffset.y
        width: root.target.width
        height: root.target.height
        source: root.target
        blurEnabled: true
        blur: 1.0
        blurMax: 48
    }
}
