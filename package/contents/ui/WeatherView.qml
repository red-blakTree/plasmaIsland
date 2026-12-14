import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Weather details: now, feels-like / humidity / wind, air quality, sun and update time,
// today's day and night, the past 24 hours (NMC only) and the next days.
Item {
    id: view

    property var weather: null     // a Weather item
    property string language: ""  // "" = system
    property var locale: Qt.locale()

    Translator { id: t; language: view.language }
    property real u: 1

    readonly property bool ready: !!weather && weather.available

    // The card follows its content: as wide as the longest line (clamped so it never looks
    // cramped and very long city names elide instead of stretching it off-screen) and as tall
    // as the rows it actually shows — Amap has no AQI, sun times or 24 h chart.
    readonly property bool hasHistory: !!weather && !!weather.history && weather.history.length > 1
    implicitWidth: Math.round(Math.max(320 * u, Math.min(560 * u, content.implicitWidth + 32 * u)))
    implicitHeight: ready ? Math.round(content.implicitHeight + 32 * u) : Math.round(96 * u)

    readonly property color dim: "#9a9a9a"

    function dayLabel(d) {
        return view.locale.toString(d, "ddd");
    }

    // AQI, sunrise/sunset and the last update.
    function metaText() {
        const w = view.weather;
        if (!w) {
            return "";
        }
        const parts = [];
        if (w.aqi >= 0) {
            parts.push("AQI " + w.aqi);
        }
        if (w.sunrise) {
            parts.push(t.tr("Sunrise %1", w.sunrise));
        }
        if (w.sunset) {
            parts.push(t.tr("Sunset %1", w.sunset));
        }
        if (w.updated) {
            parts.push(t.tr("Updated %1", w.updated));
        }
        return parts.join(" · ");
    }

    // Today's daytime and nighttime conditions and winds.
    function dayNightText() {
        const w = view.weather;
        if (!w) {
            return "";
        }
        const parts = [];
        if (w.dayText) {
            parts.push(t.tr("Day %1", t.tr(w.dayText)) + (w.dayWind ? " " + w.dayWind : ""));
        }
        if (w.nightText) {
            parts.push(t.tr("Night %1", t.tr(w.nightText)) + (w.nightWind ? " " + w.nightWind : ""));
        }
        return parts.join(" · ");
    }

    function historyRange() {
        const data = view.weather ? view.weather.history : [];
        if (data.length < 2) {
            return "";
        }
        let lo = Infinity;
        let hi = -Infinity;
        for (const v of data) {
            lo = Math.min(lo, v);
            hi = Math.max(hi, v);
        }
        return view.weather.deg(lo) + " – " + view.weather.deg(hi);
    }

    // --- Loading / unavailable ----------------------------------------------
    Text {
        anchors.centerIn: parent
        visible: !view.ready
        text: view.weather && view.weather.failed ? t.tr("Weather unavailable") : t.tr("Loading weather…")
        color: view.dim
        font.pixelSize: Math.round(14 * view.u)
        font.weight: Font.Medium
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 16 * view.u
        spacing: 10 * view.u
        visible: view.ready

        // Now.
        RowLayout {
            Layout.fillWidth: true
            spacing: 12 * view.u

            Kirigami.Icon {
                implicitWidth: 48 * view.u
                implicitHeight: 48 * view.u
                source: view.weather ? view.weather.iconName : ""
            }
            Text {
                text: view.weather ? view.weather.deg(view.weather.temperature) : ""
                color: "white"
                font.pixelSize: Math.round(34 * view.u)
                font.weight: Font.DemiBold
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1 * view.u
                Text {
                    Layout.fillWidth: true
                    text: view.weather ? t.tr(view.weather.condition) : ""
                    color: "white"
                    font.pixelSize: Math.round(14 * view.u)
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: view.weather ? view.weather.placeName : ""
                    color: view.dim
                    font.pixelSize: Math.round(12 * view.u)
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
            }
            Text {
                Layout.alignment: Qt.AlignTop
                text: view.weather
                      ? t.tr("H:%1  L:%2", view.weather.deg(view.weather.high), view.weather.deg(view.weather.low))
                      : ""
                color: view.dim
                font.pixelSize: Math.round(12 * view.u)
                font.weight: Font.Medium
            }
        }

        // Feels like · humidity · wind.
        Text {
            Layout.fillWidth: true
            color: view.dim
            font.pixelSize: Math.round(12 * view.u)
            font.weight: Font.Medium
            elide: Text.ElideRight
            text: {
                const w = view.weather;
                if (!w) {
                    return "";
                }
                const parts = [];
                if (!isNaN(w.feelsLike)) {
                    parts.push(t.tr("Feels like %1", w.deg(w.feelsLike)));
                }
                if (w.humidity >= 0) {
                    parts.push(t.tr("Humidity %1%", w.humidity));
                }
                if (!isNaN(w.windSpeed)) {
                    parts.push(t.tr("Wind %1 %2", Math.round(w.windSpeed), t.tr(w.windUnit)));
                } else if (w.windText) {
                    parts.push(w.windText);
                }
                return parts.join(" · ");
            }
        }

        // Air quality, sun and update time.
        Text {
            Layout.fillWidth: true
            visible: text !== ""
            color: view.dim
            font.pixelSize: Math.round(12 * view.u)
            font.weight: Font.Medium
            elide: Text.ElideRight
            text: view.metaText()
        }

        // Today's daytime and nighttime conditions.
        Text {
            Layout.fillWidth: true
            visible: text !== ""
            color: view.dim
            font.pixelSize: Math.round(12 * view.u)
            font.weight: Font.Medium
            elide: Text.ElideRight
            text: view.dayNightText()
        }

        // Past 24 hours, from NMC's hourly observations.
        RowLayout {
            Layout.fillWidth: true
            visible: view.hasHistory
            spacing: 8 * view.u
            Text {
                Layout.fillWidth: true
                text: t.tr("Past 24 hours")
                color: view.dim
                font.pixelSize: Math.round(11 * view.u)
                font.weight: Font.Medium
            }
            Text {
                text: view.historyRange()
                color: view.dim
                font.pixelSize: Math.round(11 * view.u)
                font.weight: Font.Medium
            }
        }
        Canvas {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(26 * view.u)
            visible: view.hasHistory
            property var values: view.weather ? view.weather.history : []
            onValuesChanged: requestPaint()
            onWidthChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                if (values.length < 2) {
                    return;
                }
                const pad = 1.5 * view.u;
                let lo = Infinity;
                let hi = -Infinity;
                for (const v of values) {
                    lo = Math.min(lo, v);
                    hi = Math.max(hi, v);
                }
                const span = hi - lo || 1;
                const px = i => pad + (width - 2 * pad) * i / (values.length - 1);
                const py = v => height - pad - (height - 2 * pad) * (v - lo) / span;
                ctx.strokeStyle = "#5b9bd5";
                ctx.lineWidth = Math.max(1, 1.5 * view.u);
                ctx.lineJoin = "round";
                ctx.lineCap = "round";
                ctx.beginPath();
                for (let i = 0; i < values.length; i++) {
                    if (i === 0) {
                        ctx.moveTo(px(i), py(values[i]));
                    } else {
                        ctx.lineTo(px(i), py(values[i]));
                    }
                }
                ctx.stroke();
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#26262c"
        }

        // Next days.
        RowLayout {
            Layout.fillWidth: true
            spacing: 0
            Repeater {
                model: view.weather ? view.weather.daily : []
                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1   // equal columns
                    spacing: 4 * view.u
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: view.dayLabel(parent.modelData.time)
                        color: view.dim
                        font.pixelSize: Math.round(11 * view.u)
                        font.weight: Font.Medium
                    }
                    RowLayout {
                        readonly property var entry: parent.modelData
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 2 * view.u
                        Kirigami.Icon {
                            implicitWidth: 20 * view.u
                            implicitHeight: 20 * view.u
                            source: parent.entry.iconName
                        }
                        Kirigami.Icon {
                            visible: !!parent.entry.nightIconName
                            implicitWidth: 20 * view.u
                            implicitHeight: 20 * view.u
                            source: parent.entry.nightIconName
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: view.weather.deg(parent.modelData.high)
                        color: "white"
                        font.pixelSize: Math.round(12 * view.u)
                        font.weight: Font.DemiBold
                    }
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: view.weather.deg(parent.modelData.low)
                        color: view.dim
                        font.pixelSize: Math.round(11 * view.u)
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }
}
