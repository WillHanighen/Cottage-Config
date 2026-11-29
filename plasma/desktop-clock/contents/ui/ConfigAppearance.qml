pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_timeSize: timeSize.value
    property alias cfg_dateSize: dateSize.value
    property alias cfg_lineSpacing: lineSpacing.value
    property alias cfg_boldTime: boldTime.checked
    property alias cfg_outlineText: outlineText.checked
    property alias cfg_backdropOpacity: backdrop.value

    Controls.SpinBox {
        id: timeSize
        Kirigami.FormData.label: qsTr("Time size (px)")
        from: 20
        to: 180
        editable: true
    }

    Controls.SpinBox {
        id: dateSize
        Kirigami.FormData.label: qsTr("Date size (px)")
        from: 8
        to: 60
        editable: true
    }

    Controls.SpinBox {
        id: lineSpacing
        Kirigami.FormData.label: qsTr("Space between lines (px)")
        from: 0
        to: 40
        editable: true
    }

    Controls.CheckBox {
        id: boldTime
        text: qsTr("Use a heavier clock font")
    }

    Controls.CheckBox {
        id: outlineText
        text: qsTr("Outline the time and date")
    }

    Controls.SpinBox {
        id: backdrop
        Kirigami.FormData.label: qsTr("Dark backdrop opacity (%)")
        from: 0
        to: 100
        editable: true
    }

    Controls.Label {
        text: qsTr("Set the backdrop to 0% for text only. Resize the widget to make room for larger text.")
        wrapMode: Text.WordWrap
    }
}
