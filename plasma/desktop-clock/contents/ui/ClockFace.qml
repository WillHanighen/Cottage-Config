pragma ComponentBehavior: Bound

import QtQuick
import "ClockFormat.js" as Format

Item {
    id: clock
    property date now: new Date()
    required property bool use24Hour
    required property bool showAmPm
    required property bool showSeconds
    required property string timeFormat
    required property bool showDate
    required property string dateFormat
    required property int timeSize
    required property int dateSize
    required property int lineSpacing
    required property bool boldTime
    required property bool outlineText
    required property int backdropOpacity
    readonly property bool dateVisible: showDate && dateFormat.length > 0
    readonly property real padding: backdropOpacity > 0 ? 8 : 0
    readonly property real textScale: Math.max(0.1, Math.min(1,
        (height - 2 * padding) / (1.25 * (timeSize + (dateVisible ? dateSize : 0))
        + (dateVisible ? lineSpacing : 0))))

    anchors.fill: parent

    Timer {
        interval: 1000
        running: clock.visible
        repeat: true
        onTriggered: {
            const current = new Date()
            if (clock.showSeconds || clock.timeFormat.trim() || Math.floor(current.getTime() / 60000) !== Math.floor(clock.now.getTime() / 60000))
                clock.now = current
        }
    }

    Rectangle {
        anchors.centerIn: readout
        width: Math.min(clock.width, Math.max(timeText.paintedWidth, clock.dateVisible ? dateText.paintedWidth : 0) + 4 * clock.padding)
        height: Math.min(clock.height, readout.height + 2 * clock.padding)
        radius: 14
        color: "#0a121b"
        opacity: clock.backdropOpacity / 100
        visible: clock.backdropOpacity > 0
    }

    Column {
        id: readout
        anchors.centerIn: parent
        width: Math.max(1, clock.width - 4 * clock.padding)
        spacing: Math.round(clock.lineSpacing * clock.textScale)

        Text {
            id: timeText
            width: readout.width
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 8
            text: Format.time(clock.now, clock.use24Hour, clock.showAmPm, clock.showSeconds, clock.timeFormat)
            font.family: "Noto Sans"
            font.pixelSize: Math.max(8, Math.round(clock.timeSize * clock.textScale))
            font.weight: clock.boldTime ? Font.DemiBold : Font.Light
            color: "#f5fbff"
            style: clock.outlineText ? Text.Outline : Text.Normal
            styleColor: "#e6081017"
        }

        Text {
            id: dateText
            visible: clock.dateVisible && text.length > 0
            width: readout.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: Format.calendarDate(clock.now, clock.dateFormat)
            font.family: "Noto Sans"
            font.pixelSize: Math.max(8, Math.round(clock.dateSize * clock.textScale))
            font.letterSpacing: 1.25
            font.weight: Font.Medium
            color: "#f0f8fb"
            style: clock.outlineText ? Text.Outline : Text.Normal
            styleColor: "#ee081017"
        }
    }
}
