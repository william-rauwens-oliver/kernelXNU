// All times are monotonic milliseconds. This service is shared by both targets.
struct Countdown {
    private(set) var duration: UInt64 = 60_000
    private(set) var remaining: UInt64 = 60_000
    private(set) var deadline: UInt64?
    var alert = false

    mutating func adjust(_ seconds: Int) {
        guard deadline == nil else { return }
        duration = UInt64(min(5_999, max(1, Int(duration / 1000) + seconds))) * 1000
        reset()
    }

    mutating func reset() {
        deadline = nil
        remaining = duration
        alert = false
    }

    mutating func toggle(_ now: UInt64) {
        if deadline != nil {
            _ = tick(now)
            deadline = nil
        } else {
            if remaining == 0 { reset() }
            deadline = now + remaining
        }
    }

    @discardableResult
    mutating func tick(_ now: UInt64) -> Bool {
        guard let end = deadline else { return false }
        remaining = end > now ? end - now : 0
        if remaining > 0 { return false }
        deadline = nil
        alert = true
        return true
    }
}
