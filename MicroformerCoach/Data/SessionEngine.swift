import Foundation
import Combine

/// Drives a live instructor session: countdown per segment, auto-advance,
/// pause/resume, skip, and restart. UI observes the published state.
final class SessionEngine: ObservableObject {
    let program: Program

    @Published private(set) var index: Int = 0
    @Published private(set) var remaining: Int
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var isFinished: Bool = false

    private var timer: Timer?

    init(program: Program) {
        self.program = program
        self.remaining = program.segments.first?.durationSeconds ?? 0
    }

    deinit { timer?.invalidate() }

    // MARK: Derived state

    var current: Segment? {
        guard program.segments.indices.contains(index) else { return nil }
        return program.segments[index]
    }

    var next: Segment? {
        let n = index + 1
        guard program.segments.indices.contains(n) else { return nil }
        return program.segments[n]
    }

    /// True when the upcoming segment changes the spring configuration.
    var springChangesNext: Bool {
        guard let current, let next else { return false }
        return current.spring.summary != next.spring.summary
    }

    var segmentProgress: Double {
        guard let current, current.durationSeconds > 0 else { return 0 }
        let done = current.durationSeconds - remaining
        return min(max(Double(done) / Double(current.durationSeconds), 0), 1)
    }

    /// Whole-program progress including the partially-elapsed current segment.
    var overallProgress: Double {
        let total = program.totalDuration
        guard total > 0 else { return 0 }
        let before = program.segments.prefix(index).reduce(0) { $0 + $1.durationSeconds }
        let withinCurrent = (current?.durationSeconds ?? 0) - remaining
        return min(max(Double(before + withinCurrent) / Double(total), 0), 1)
    }

    var elapsedOverall: Int {
        let before = program.segments.prefix(index).reduce(0) { $0 + $1.durationSeconds }
        return before + ((current?.durationSeconds ?? 0) - remaining)
    }

    var remainingOverall: Int { max(program.totalDuration - elapsedOverall, 0) }

    // MARK: Controls

    func start() {
        guard !isRunning, !isFinished else { return }
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func toggle() { isRunning ? pause() : start() }

    func next(autoStart: Bool = true) {
        guard index + 1 < program.segments.count else {
            finish()
            return
        }
        index += 1
        remaining = program.segments[index].durationSeconds
        if autoStart && !isRunning { /* keep current run state */ }
    }

    func previous() {
        isFinished = false
        // If we're more than 2s into a segment, restart it first; otherwise go back.
        if let current, (current.durationSeconds - remaining > 2 || index == 0) {
            remaining = current.durationSeconds
        } else if index > 0 {
            index -= 1
            remaining = program.segments[index].durationSeconds
        }
    }

    func restart() {
        pause()
        index = 0
        remaining = program.segments.first?.durationSeconds ?? 0
        isFinished = false
    }

    private func tick() {
        guard remaining > 0 else {
            advanceOrFinish()
            return
        }
        remaining -= 1
        if remaining == 0 { advanceOrFinish() }
    }

    private func advanceOrFinish() {
        if index + 1 < program.segments.count {
            index += 1
            remaining = program.segments[index].durationSeconds
        } else {
            finish()
        }
    }

    private func finish() {
        pause()
        isFinished = true
        remaining = 0
    }
}
