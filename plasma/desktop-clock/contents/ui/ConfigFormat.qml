pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami
import "ClockFormat.js" as Format

Kirigami.FormLayout {
    id: page

    property alias cfg_use24Hour: twentyFour.checked
    property alias cfg_showAmPm: amPm.checked
    property alias cfg_showSeconds: seconds.checked
    property alias cfg_timeFormat: timePattern.text
    property alias cfg_showDate: showDate.checked
    property alias cfg_dateFormat: pattern.text

    readonly property date example: new Date(2025, 2, 7, 21, 5, 9)
    readonly property var presets: [
        "dddd, MMMM d", "MMMM ordinal, yyyy", "MMMM d, yyyy", "MMM d, yyyy", "d MMMM yyyy", "d MMM yyyy",
        "yyyy MMMM d", "MM/dd/yyyy", "MM-dd-yyyy", "dd/MM/yyyy", "dd.MM.yyyy",
        "dd-MM-yyyy", "yyyy-MM-dd", "yyyy/MM/dd", "m/d/yy", "dd MM yyyy"
    ]

    Controls.CheckBox {
        id: twentyFour
        Kirigami.FormData.label: qsTr("Clock format")
        text: qsTr("Use 24-hour time")
        enabled: !timePattern.text.trim()
    }

    Controls.CheckBox {
        id: amPm
        text: qsTr("Show AM/PM")
        enabled: !twentyFour.checked && !timePattern.text.trim()
    }

    Controls.CheckBox {
        id: seconds
        text: qsTr("Show seconds")
        enabled: !timePattern.text.trim()
    }

    Controls.TextField {
        id: timePattern
        Kirigami.FormData.label: qsTr("Custom time format")
        placeholderText: qsTr("Leave blank to use the options above")
    }

    Controls.Label {
        text: qsTr("H / HH: 24-hour     h / hh: 12-hour\nm / mm: minutes     s / ss: seconds\nAP / ap: AM/PM or am/pm\nExamples: HH.mm.ss, h:mm AP, h 'hours' mm")
        wrapMode: Text.WordWrap
    }

    Controls.CheckBox {
        id: showDate
        Kirigami.FormData.label: qsTr("Date")
        text: qsTr("Show date")
    }

    Controls.ComboBox {
        Kirigami.FormData.label: qsTr("Date preset")
        enabled: showDate.checked
        model: [qsTr("Custom")].concat(page.presets)
        currentIndex: 1 + page.presets.indexOf(pattern.text)
        onActivated: (index) => {
            if (index > 0)
                pattern.text = page.presets[index - 1]
            else
                pattern.forceActiveFocus()
        }
    }

    Controls.TextField {
        id: pattern
        Kirigami.FormData.label: qsTr("Date format")
        enabled: showDate.checked
        placeholderText: "yyyy-MM-dd"
    }

    Controls.Label {
        enabled: showDate.checked
        text: qsTr("Day: d, dd, ddd, dddd, ordinal (7th)\nMonth: m, mm, mmm, mmmm\nYear: yy, yyyy\nUse /, ., -, spaces, or commas between fields.\nPut literal text in single quotes.")
        wrapMode: Text.WordWrap
    }

    Controls.Label {
        Kirigami.FormData.label: qsTr("Preview")
        text: Format.time(page.example, twentyFour.checked, amPm.checked, seconds.checked, timePattern.text)
              + (showDate.checked && pattern.text
                 ? "\n" + Format.calendarDate(page.example, pattern.text) : "")
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
    }
}
