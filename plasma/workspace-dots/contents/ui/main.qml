pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    TaskManager.VirtualDesktopInfo { id: desktops }

    function activateDesktop(position: int): void {
        DBus.SessionBus.asyncCall({
            service: "org.kde.KWin",
            path: "/KWin",
            iface: "org.kde.KWin",
            member: "setCurrentDesktop",
            signature: "i",
            arguments: [position]
        }, () => {}, error => console.warn("Workspace Dots:", error))
    }

    fullRepresentation: Item {
        implicitWidth: dots.implicitWidth
        implicitHeight: dots.implicitHeight
        Layout.preferredWidth: implicitWidth

        Row {
            id: dots
            anchors.centerIn: parent

            Repeater {
                model: desktops.desktopIds

                delegate: AbstractButton {
                    id: dot
                    required property int index
                    required property var modelData
                    readonly property bool active: modelData === desktops.currentDesktop
                    width: 20
                    height: 24
                    text: desktops.desktopNames[index] || qsTr("Workspace %1").arg(index + 1)
                    Accessible.name: text
                    Accessible.selected: active
                    onClicked: root.activateDesktop(index + 1)
                    ToolTip.visible: hovered
                    ToolTip.text: text
                    background: null
                    contentItem: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: dot.active ? 12 : 5
                            height: 5
                            radius: 2.5
                            color: Kirigami.Theme.textColor
                            opacity: dot.active || dot.hovered || dot.visualFocus ? 1 : 0.55
                        }
                    }
                }
            }
        }
    }
}
