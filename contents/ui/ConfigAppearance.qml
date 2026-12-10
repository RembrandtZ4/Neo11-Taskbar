/*
    Neo11 Taskleiste – Einstellungen: Darstellung
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQC

KCM.SimpleKCM {
    property alias cfg_alignment: alignment.currentIndex
    property alias cfg_iconSize: iconSize.value
    property alias cfg_buttonSize: buttonSize.value
    property alias cfg_spacing: spacing.value
    property alias cfg_hoverRadius: hoverRadius.value
    property alias cfg_hoverStrength: hoverStrength.value
    property alias cfg_indicatorStyle: indicatorStyle.currentIndex
    property alias cfg_indicatorAccent: indicatorAccent.checked
    property alias cfg_groupStack: groupStack.checked
    property alias cfg_groupCount: groupCount.checked
    property alias cfg_showProgress: showProgress.checked
    property alias cfg_showProgressCount: showProgressCount.checked
    property alias cfg_progressStyle: progressStyle.currentIndex
    property alias cfg_progressThickness: progressThickness.value
    property alias cfg_progressMargin: progressMargin.value
    property alias cfg_progressAccent: progressAccent.checked
    property alias cfg_progressColor: progressColor.color
    property alias cfg_progressPausedColor: progressPausedColor.color
    property alias cfg_progressErrorColor: progressErrorColor.color
    property alias cfg_progressBlink: progressBlink.checked
    property alias cfg_progressSources: progressSources.text

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: alignment
            Kirigami.FormData.label: "Ausrichtung:"
            model: ["Links", "Mitte (Windows 11)"]
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Größe"
        }

        RowLayout {
            Kirigami.FormData.label: "Symbolgröße:"
            QQC2.Slider {
                id: iconSize
                from: 16
                to: 64
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label {
                text: iconSize.value + " px" + (iconSize.value === 24 ? "  (Windows 11)" : "")
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Knopfgröße:"
            QQC2.Slider {
                id: buttonSize
                from: 20
                to: 80
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label {
                text: buttonSize.value + " px" + (buttonSize.value === 40 ? "  (Windows 11)" : "")
            }
        }

        QQC2.Label {
            text: "Der Knopf ist das Feld, das beim Drüberfahren aufleuchtet.\nEr wird nie größer als die Leiste."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        RowLayout {
            Kirigami.FormData.label: "Abstand zwischen Knöpfen:"
            QQC2.Slider {
                id: spacing
                from: 0
                to: 24
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label {
                text: spacing.value + " px"
            }
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Aussehen"
        }

        RowLayout {
            Kirigami.FormData.label: "Ecken abrunden:"
            QQC2.Slider {
                id: hoverRadius
                from: 0
                to: 20
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label {
                text: hoverRadius.value + " px"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Helligkeit beim Drüberfahren:"
            QQC2.Slider {
                id: hoverStrength
                from: 2
                to: 30
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label {
                text: hoverStrength.value + " %"
            }
        }

        QQC2.ComboBox {
            id: indicatorStyle
            Kirigami.FormData.label: "Laufende Programme anzeigen:"
            model: ["Strich (wie Windows 11)", "Punkt", "Gar nicht"]
        }

        QQC2.CheckBox {
            id: indicatorAccent
            text: "Aktives Fenster in Akzentfarbe markieren"
        }

        QQC2.CheckBox {
            id: groupStack
            Kirigami.FormData.label: "Mehrere Fenster:"
            text: "Als Stapel andeuten (Kacheln hinter dem Symbol)"
        }
        QQC2.CheckBox {
            id: groupCount
            text: "Anzahl der Fenster am Symbol zeigen"
        }

        QQC2.CheckBox {
            id: showProgress
            Kirigami.FormData.label: "Fortschritt:"
            text: "Fortschritt auf dem Symbol zeigen (z. B. Kopieren in Neo Explorer)"
        }
        QQC2.CheckBox {
            id: showProgressCount
            enabled: showProgress.checked
            text: "Zähler oben rechts zeigen (z. B. noch offene Dateien)"
        }
        QQC2.ComboBox {
            id: progressStyle
            enabled: showProgress.checked
            Kirigami.FormData.label: "Darstellung:"
            model: ["Balken unten am Symbol", "Ganzer Knopf füllt sich"]
        }
        QQC2.SpinBox {
            id: progressThickness
            enabled: showProgress.checked && progressStyle.currentIndex === 0
            Kirigami.FormData.label: "Balkendicke (px):"
            from: 2; to: 16
        }
        QQC2.SpinBox {
            id: progressMargin
            enabled: showProgress.checked && progressStyle.currentIndex === 0
            Kirigami.FormData.label: "Abstand zum Rand (px):"
            from: 0; to: 20
        }
        RowLayout {
            Kirigami.FormData.label: "Farbe – läuft:"
            enabled: showProgress.checked
            QQC2.CheckBox { id: progressAccent; text: "Akzentfarbe" }
            KQC.ColorButton { id: progressColor; enabled: !progressAccent.checked; dialogTitle: "Farbe – läuft" }
        }
        KQC.ColorButton {
            id: progressPausedColor
            enabled: showProgress.checked
            Kirigami.FormData.label: "Farbe – angehalten:"
            dialogTitle: "Farbe – angehalten"
        }
        KQC.ColorButton {
            id: progressErrorColor
            enabled: showProgress.checked
            Kirigami.FormData.label: "Farbe – Fehler:"
            dialogTitle: "Farbe – Fehler"
        }
        QQC2.CheckBox {
            id: progressBlink
            enabled: showProgress.checked
            text: "Bei Fehler Symbol blinken lassen"
        }
        QQC2.TextArea {
            id: progressSources
            enabled: showProgress.checked
            Kirigami.FormData.label: "Quellen (D-Bus):"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            font.family: "monospace"
            wrapMode: TextEdit.NoWrap
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: "Je Zeile: D-Bus-Name und Objektpfad des Programms, das Fortschritt meldet. Neo Explorer ist voreingestellt. Programme, die Plasma direkt unterstützt, laufen zusätzlich über Plasma, wenn verfügbar."
        }
    }
}
