import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Pomodoro card: the current phase, remaining time, round and the controls.
Item {
    id: view

    property var pomodoro: null
    property string language: ""
    property real u: 1

    Translator { id: t; language: view.language }

    readonly property bool ready: !!pomodoro
    readonly property color dim: "#9a9a9a"

    implicitWidth: ready ? Math.round(Math.max(280 * u, content.implicitWidth + 32 * u))
                         : Math.round(300 * u)
    implicitHeight: ready ? Math.round(content.implicitHeight + 32 * u)
                          : Math.round(96 * u)

    function phaseLabel(phase) {
        return phase === "short" ? t.tr("Short break")
             : phase === "long" ? t.tr("Long break") : t.tr("Focus");
    }
    function phaseText() {
        return view.pomodoro && view.pomodoro.finished
            ? t.tr("Finished") : view.phaseLabel(view.pomodoro ? view.pomodoro.phase : "work");
    }
    function roundLabel() {
        const p = view.pomodoro;
        if (!p) {
            return "";
        }
        const total = Math.max(1, p.sessionRounds);
        const current = p.finished ? total : Math.min(total, p.completedRounds + 1);
        return t.tr("Round %1 of %2", current, total);
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 16 * view.u
        spacing: 10 * view.u
        visible: view.ready

        RowLayout {
            Layout.fillWidth: true
            spacing: 8 * view.u
            Text {
                Layout.fillWidth: true
                text: view.pomodoro ? view.phaseText() : ""
                color: "white"
                font.pixelSize: Math.round(15 * view.u)
                font.weight: Font.DemiBold
            }
            Text {
                text: view.roundLabel()
                color: view.dim
                font.pixelSize: Math.round(11 * view.u)
                font.weight: Font.Medium
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: view.pomodoro ? view.pomodoro.timeText : ""
            color: "white"
            font.pixelSize: Math.round(44 * view.u)
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Math.round(4 * view.u)
            radius: height / 2
            color: "#26262c"

            Rectangle {
                width: view.pomodoro && view.pomodoro.total > 0
                    ? parent.width * (1 - view.pomodoro.remaining / view.pomodoro.total)
                    : 0
                height: parent.height
                radius: height / 2
                color: "#5b9bd5"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8 * view.u

            PomButton {
                Layout.fillWidth: true
                label: view.pomodoro && view.pomodoro.running ? t.tr("Pause") : t.tr("Start")
                onClicked: view.pomodoro.toggle()
            }
            PomButton {
                label: t.tr("Skip")
                enabled: view.pomodoro && !view.pomodoro.finished
                onClicked: view.pomodoro.skip()
            }
            PomButton {
                label: t.tr("Reset")
                onClicked: view.pomodoro.reset()
            }
        }
    }

    component PomButton: Rectangle {
        id: button
        property string label: ""
        signal clicked()
        implicitHeight: Math.round(28 * view.u)
        implicitWidth: labelText.implicitWidth + Math.round(26 * view.u)
        radius: height / 2
        color: area.containsMouse ? "#2c2c32" : "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        opacity: button.enabled ? 1 : 0.4
        Text {
            id: labelText
            anchors.centerIn: parent
            text: button.label
            color: "white"
            font.pixelSize: Math.round(12 * view.u)
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: area
            anchors.fill: parent
            enabled: button.enabled
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }
}
