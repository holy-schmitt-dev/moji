//
//  ModifierRelease.swift
//  Moji
//

/// Time source and sleep for bounded waits, so tests can run instantly.
protocol PollClock {
    /// Time since an arbitrary fixed start.
    var now: Duration { get }
    func sleep(_ duration: Duration) async
}

struct SystemPollClock: PollClock {
    private let start = ContinuousClock.now

    var now: Duration { start.duration(to: .now) }

    func sleep(_ duration: Duration) async {
        try? await Task.sleep(for: duration)
    }
}

/// Checks `condition` every `interval` until it holds or `timeout` has passed.
/// Returns whether it held.
func poll(
    every interval: Duration,
    timeout: Duration,
    clock: PollClock,
    until condition: () -> Bool
) async -> Bool {
    let deadline = clock.now + timeout
    while !condition() {
        guard clock.now < deadline else { return false }
        await clock.sleep(interval)
    }
    return true
}

/// The keys physically held right now. The app reads the hardware modifier flags.
protocol ModifierState {
    var isOptionHeld: Bool { get }
}

/// Waits, bounded, for the Option key from the Option+M hotkey to be let go,
/// so synthetic Command keys are not seen as Option+Command.
struct ModifierRelease {
    let modifiers: ModifierState
    let clock: PollClock
    var interval: Duration = .milliseconds(10)
    var timeout: Duration = .seconds(1)

    /// Returns true when Option is up, false when it was still held at the deadline.
    @discardableResult
    func waitForOptionRelease() async -> Bool {
        await poll(every: interval, timeout: timeout, clock: clock) {
            !modifiers.isOptionHeld
        }
    }
}
