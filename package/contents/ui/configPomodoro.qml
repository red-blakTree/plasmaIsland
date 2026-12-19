import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

// Pomodoro settings: the length of every phase, the long-break interval and automatic start.
KCM.SimpleKCM {
    id: page

    property string cfg_language
    property alias cfg_pomodoroWork: workBox.value
    property alias cfg_pomodoroShort: shortBox.value
    property alias cfg_pomodoroLong: longBox.value
    property alias cfg_pomodoroRounds: roundsBox.value
    property alias cfg_pomodoroSessionRounds: sessionBox.value
    property alias cfg_pomodoroAutoStart: autoBox.checked

    Translator { id: t; language: page.cfg_language }

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: workBox
            Kirigami.FormData.label: t.tr("Focus:")
            from: 1
            to: 180
            textFromValue: (value, locale) => t.tr("%1 min", value)
            valueFromText: (text, locale) => parseInt(text) || 25
        }
        QQC2.SpinBox {
            id: shortBox
            Kirigami.FormData.label: t.tr("Short break:")
            from: 1
            to: 60
            textFromValue: (value, locale) => t.tr("%1 min", value)
            valueFromText: (text, locale) => parseInt(text) || 5
        }
        QQC2.SpinBox {
            id: longBox
            Kirigami.FormData.label: t.tr("Long break:")
            from: 1
            to: 120
            textFromValue: (value, locale) => t.tr("%1 min", value)
            valueFromText: (text, locale) => parseInt(text) || 15
        }
        QQC2.SpinBox {
            id: sessionBox
            Kirigami.FormData.label: t.tr("Rounds:")
            from: 1
            to: 12
            textFromValue: (value, locale) => t.tr("%1 rounds", value)
            valueFromText: (text, locale) => parseInt(text) || 4
        }
        QQC2.Label {
            text: t.tr("One round is a focus period plus its break.")
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        QQC2.SpinBox {
            id: roundsBox
            Kirigami.FormData.label: t.tr("Long break after:")
            from: 1
            to: 12
            textFromValue: (value, locale) => t.tr("%1 focus periods", value)
            valueFromText: (text, locale) => parseInt(text) || 4
        }
        QQC2.CheckBox {
            id: autoBox
            Kirigami.FormData.label: t.tr("Phases:")
            text: t.tr("Start the next phase automatically")
        }
    }
}
