pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    readonly property real zoom: Math.max(width / 2560, height / 1440)
    property int tick: 0
    readonly property int frame: tick % 40

    Timer {
        interval: 100
        running: root.visible && base.status === Image.Ready && ripples.status === Image.Ready
        repeat: true
        onTriggered: root.tick = (root.tick + 1) % 240
    }

    Item {
        anchors.centerIn: parent
        width: 2560 * root.zoom
        height: 1440 * root.zoom

        Image {
            id: base
            anchors.fill: parent
            source: "river.jpg"
            asynchronous: true
        }

        Item {
            x: 512 * root.zoom
            y: 1056 * root.zoom
            width: 1152 * root.zoom
            height: 384 * root.zoom
            clip: true

            Image {
                id: ripples
                source: "water.png"
                asynchronous: true
                width: parent.width * 8
                height: parent.height * 5
                x: -parent.width * (root.frame % 8)
                y: -parent.height * Math.floor(root.frame / 8)
            }
        }

        Repeater {
            model: 8
            delegate: Rectangle {
                required property int index
                readonly property real phase: 2 * Math.PI * (root.tick / 240 + index * 0.129)
                x: root.zoom * ((index < 4 ? 290 : 1830) + (index % 4) * 106 + Math.sin(phase) * 64)
                y: root.zoom * (1150 + (index % 4) * 52 + Math.cos(phase * 2) * 34)
                width: Math.max(2, 4 * root.zoom)
                height: width
                radius: width / 2
                color: "#f6dc83"
                opacity: 0.64 * Math.pow(0.5 + 0.5 * Math.sin(phase * 3), 3)
            }
        }
    }

}
