pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property var repeater: null
    readonly property string markerBindingName: "local.cottage.dock-window-count.marker-binding"
    property int attempts: 0

    fullRepresentation: Item {
        Layout.maximumWidth: 0
        Layout.preferredWidth: 0
        implicitWidth: 0
        visible: false
    }

    function findRepeater(node: var): var {
        if (typeof node.itemAt === "function" && node.itemAdded !== undefined) {
            for (let i = 0; i < node.count; ++i) {
                const task = node.itemAt(i);
                if (task?.tasksRoot?.iconsOnly && task.childCount !== undefined && !task.inPopup)
                    return node;
            }
        }
        for (const child of node.children) {
            const found = findRepeater(child);
            if (found)
                return found;
        }
        return null;
    }

    function attach(task: var): void {
        if (!task?.tasksRoot?.iconsOnly || task.inPopup)
            return;
        for (const child of task.children) {
            if (child.elementId === "group-expander-bottom"
                    && !child.children.some(item => item.objectName === root.markerBindingName)) {
                markerBinding.createObject(child, {marker: child, task: task});
            }
        }
    }

    Component {
        id: markerBinding
        Item {
            id: indicator
            objectName: root.markerBindingName
            required property Item marker
            required property var task
            Binding {
                target: indicator.marker
                property: "elementId"
                value: indicator.task.childCount >= 3 ? "group-expander-bottom-three" : "group-expander-bottom"
            }
        }
    }

    Connections {
        target: root.repeater
        function onItemAdded(index, item) {
            Qt.callLater(root.attach, item);
        }
    }

    Timer {
        interval: 250
        running: !root.repeater && root.attempts < 20
        repeat: true
        onTriggered: {
            ++root.attempts;
            for (let node = root.parent; node && !root.repeater; node = node.parent)
                root.repeater = root.findRepeater(node);
            if (root.repeater) {
                for (let i = 0; i < root.repeater.count; ++i)
                    root.attach(root.repeater.itemAt(i));
            }
        }
    }
}
