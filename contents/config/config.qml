import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Darstellung"
        icon: "preferences-desktop-theme"
        source: "ConfigAppearance.qml"
    }
    ConfigCategory {
        name: "Verhalten"
        icon: "preferences-desktop"
        source: "ConfigBehavior.qml"
    }
}
