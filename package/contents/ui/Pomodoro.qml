import QtQuick

// Pomodoro core: focus -> short break, with a long break after the configured number of
// focus periods. The card view and the pill only read these properties and call the methods.
Item {
    id: pomodoro

    property int workMinutes: 25
    property int shortMinutes: 5
    property int longMinutes: 15
    property int rounds: 4
    property bool autoStart: true

    property string phase: "work"   // "work", "short" or "long"
    property int done: 0             // focus periods completed in this cycle
    property bool running: false
    property bool started: false     // the current phase has been started
    property double endAt: 0         // ms; while running
    property int remaining: Math.max(1, workMinutes) * 60    // seconds left

    readonly property int total: Math.max(1, minutes(phase)) * 60
    readonly property string timeText: {
        const s = Math.max(0, pomodoro.remaining);
        const m = Math.floor(s / 60);
        const sec = s % 60;
        return (m < 10 ? "0" : "") + m + ":" + (sec < 10 ? "0" : "") + sec;
    }

    function minutes(phaseName) {
        return phaseName === "short" ? shortMinutes
             : phaseName === "long" ? longMinutes : workMinutes;
    }
    function resetRemaining() {
        remaining = Math.max(1, minutes(phase)) * 60;
    }
    function start() {
        if (running) {
            return;
        }
        if (remaining <= 0) {
            resetRemaining();
        }
        endAt = Date.now() + remaining * 1000;
        started = true;
        running = true;
    }
    function pause() {
        if (!running) {
            return;
        }
        remaining = Math.max(0, Math.ceil((endAt - Date.now()) / 1000));
        running = false;
    }
    function toggle() {
        if (running) {
            pause();
        } else {
            start();
        }
    }
    function reset() {
        running = false;
        started = false;
        resetRemaining();
    }
    function skip() {
        advance(false);
    }
    function tick() {
        if (!running) {
            return;
        }
        const left = Math.max(0, Math.ceil((endAt - Date.now()) / 1000));
        if (left !== remaining) {
            remaining = left;
        }
        if (left <= 0) {
            advance(true);
        }
    }
    // Moves to the next phase; only a focus period that really finished counts towards a round.
    function advance(completed) {
        let nextPhase;
        if (phase === "work") {
            if (completed) {
                done = done + 1;
            }
            nextPhase = done > 0 && done % Math.max(1, rounds) === 0 ? "long" : "short";
        } else {
            nextPhase = "work";
            if (phase === "long") {
                done = 0;
            }
        }
        phase = nextPhase;
        resetRemaining();
        running = false;
        started = false;
        if (autoStart) {
            start();
        }
    }
    // Durations changed while idle take effect right away.
    function syncIdle() {
        if (!running && !started) {
            resetRemaining();
        }
    }
    onWorkMinutesChanged: syncIdle()
    onShortMinutesChanged: syncIdle()
    onLongMinutesChanged: syncIdle()
    Component.onCompleted: resetRemaining()

    Timer {
        interval: 250
        repeat: true
        running: pomodoro.running
        onTriggered: pomodoro.tick()
    }
}
