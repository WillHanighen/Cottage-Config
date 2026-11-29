import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    implicitWidth: 390
    implicitHeight: 122

    fullRepresentation: Item {
        ClockFace {
            use24Hour: Plasmoid.configuration.use24Hour
            showAmPm: Plasmoid.configuration.showAmPm
            showSeconds: Plasmoid.configuration.showSeconds
            timeFormat: Plasmoid.configuration.timeFormat
            showDate: Plasmoid.configuration.showDate
            dateFormat: Plasmoid.configuration.dateFormat
            timeSize: Plasmoid.configuration.timeSize
            dateSize: Plasmoid.configuration.dateSize
            lineSpacing: Plasmoid.configuration.lineSpacing
            boldTime: Plasmoid.configuration.boldTime
            outlineText: Plasmoid.configuration.outlineText
            backdropOpacity: Plasmoid.configuration.backdropOpacity
        }
    }
}
