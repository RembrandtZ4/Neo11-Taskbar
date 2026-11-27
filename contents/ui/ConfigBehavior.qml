/*
    Neo11 Taskleiste – Einstellungen: Verhalten
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_showToolTips: showToolTips.checked
    property alias cfg_showThumbnails: showThumbnails.checked
    property alias cfg_groupWindows: groupWindows.checked
    property alias cfg_minimizeActive: minimizeActive.checked
    property alias cfg_middleClickAction: middleClickAction.currentIndex
    property alias cfg_onlyCurrentDesktop: onlyCurrentDesktop.checked
    property alias cfg_onlyCurrentScreen: onlyCurrentScreen.checked
    property alias cfg_onlyCurrentActivity: onlyCurrentActivity.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: showToolTips
            Kirigami.FormData.label: "Beim Drüberfahren:"
            text: "Infofenster anzeigen"
        }
        QQC2.CheckBox {
            id: showThumbnails
            enabled: showToolTips.checked
            text: "Fenstervorschau (Live-Bild) anzeigen"
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: groupWindows
            Kirigami.FormData.label: "Fenster:"
            text: "Fenster desselben Programms zusammenfassen"
        }
        QQC2.CheckBox {
            id: minimizeActive
            text: "Klick auf das aktive Fenster minimiert es"
        }

        QQC2.ComboBox {
            id: middleClickAction
            Kirigami.FormData.label: "Mittlere Maustaste:"
            model: ["Neues Fenster öffnen", "Fenster schließen", "Nichts tun"]
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: onlyCurrentDesktop
            Kirigami.FormData.label: "Nur Fenster zeigen:"
            text: "von der aktuellen Arbeitsfläche"
        }
        QQC2.CheckBox {
            id: onlyCurrentScreen
            text: "vom Bildschirm dieser Leiste"
        }
        QQC2.CheckBox {
            id: onlyCurrentActivity
            text: "aus der aktuellen Aktivität"
        }

        QQC2.Label {
            text: "Tipp: Programme aus dem Startmenü auf die Taskleiste ziehen, um sie anzuheften.\nKnöpfe lassen sich mit gedrückter Maustaste verschieben."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }
    }
}
