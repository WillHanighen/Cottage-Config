import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: qsTr("Date and time")
        icon: "preferences-system-time"
        source: "ConfigFormat.qml"
    }
    ConfigCategory {
        name: qsTr("Appearance")
        icon: "preferences-desktop-theme"
        source: "ConfigAppearance.qml"
    }
}
