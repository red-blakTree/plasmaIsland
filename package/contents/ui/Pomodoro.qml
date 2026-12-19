import QtQuick

// Pomodoro core: focus -> short break, with a long break after the configured number of
// focus periods. One round is a focus period plus the break after it (short or long); after
// the configured number of rounds the session finishes.
Item {
    id: pomodoro

    property int workMinutes: 25
    property int shortMinutes: 5
    property int longMinutes: 15
    property int rounds: 4          // focus periods before a long break
    property int sessionRounds: 4   // focus + break rounds in one session
    property bool autoStart: true

    property string phase: "work"   // "work", "short" or "long"
    property int done: 0             // focus periods completed in this cycle
    property int completedRounds: 0  // rounds (focus + break) completed
    property bool roundWorkDone: false   // the focus of the current round finished
    property bool finished: false    // all rounds of the session are done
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
    function startNewSession() {
        completedRounds = 0;
        done = 0;
        roundWorkDone = false;
        finished = false;
        phase = "work";
        resetRemaining();
        running = false;
        started = false;
    }
    function start() {
        if (finished) {
            startNewSession();
        }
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
        startNewSession();
    }
    function skip() {
        if (finished) {
            return;
        }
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
    // Moves to the next phase. A round ends when its break ends, short or long; the focus
    // only counts towards the round if it actually finished.
    function advance(completed) {
        if (phase === "work") {
            if (completed) {
                done = done + 1;
                roundWorkDone = true;
            } else {
                roundWorkDone = false;
            }
            phase = done > 0 && done % Math.max(1, rounds) === 0 ? "long" : "short";
            resetRemaining();
            running = false;
            started = false;
            if (autoStart) {
                start();
            }
            return;
        }
        if (roundWorkDone) {
            completedRounds = completedRounds + 1;
        }
        roundWorkDone = false;
        if (phase === "long") {
            done = 0;
        }
        if (completedRounds >= Math.max(1, sessionRounds)) {
            finished = true;
            phase = "work";
            remaining = 0;
            running = false;
            started = false;
            return;
        }
        phase = "work";
        resetRemaining();
        running = false;
        started = false;
        if (autoStart) {
            start();
        }
    }
    // Durations changed while idle take effect right away.
    function syncIdle() {
        if (!running && !started && !finished) {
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
