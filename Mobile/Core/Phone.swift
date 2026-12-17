// No Foundation or host APIs here. Both targets use the same event loop state.
enum Page: UInt8 {
    case home, clock, calculator, palette, system, asleep
}

struct Calculator {
    var value = 0
    var subtotal = 0
    var operation = 0
    var replace = true
    var error = false

    // 0...9, 10 clear, 11 =, 12 +, 13 -, 14 multiply, 15 divide
    mutating func key(_ key: Int) {
        if key == 10 { self = Calculator(); return }
        guard !error else { return }
        if key < 10 {
            if replace { value = 0; replace = false }
            if value <= 9_999_999 { value = value * 10 + key }
            return
        }
        if operation != 0 && !replace {
            switch operation {
            case 12: value = subtotal + value
            case 13: value = subtotal - value
            case 14: value = subtotal * value
            default:
                if value == 0 { error = true; return }
                value = subtotal / value
            }
            if value.magnitude > 99_999_999 { error = true; return }
        }
        subtotal = value
        operation = key == 11 ? 0 : key
        replace = true
    }

    static func at(_ index: Int) -> Int {
        // Rows: 789/ 456* 123- C0=+
        if index % 4 == 3 { return 15 - index / 4 }
        if index >= 12 { return index == 13 ? 0 : (index == 12 ? 10 : 11) }
        return 7 - 3 * (index / 4) + index % 4
    }
}

struct Phone {
    var page = Page.home
    var theme = 0
    var calc = Calculator()
    var started: UInt64?
    var accumulated: UInt64 = 0

    func elapsed(_ now: UInt64) -> UInt64 {
        accumulated + (started.map { now >= $0 ? now - $0 : 0 } ?? 0)
    }

    mutating func tap(_ x: Int, _ y: Int, now: UInt64) {
        guard x >= 0, x < 402, y >= 0, y < 874 else { return }
        if page == .asleep { page = .home; return }
        if y >= 750 {
            page = page == .home ? .asleep : .home
            return
        }
        switch page {
        case .home:
            if (594..<718).contains(y), (17..<385).contains(x) {
                page = Page(rawValue: UInt8((x - 17) / 92 + 1)) ?? .home
            }
        case .clock:
            if (460..<540).contains(y) {
                if (30..<195).contains(x) {
                    if started == nil { started = now }
                    else { accumulated = elapsed(now); started = nil }
                } else if (207..<372).contains(x) {
                    accumulated = 0
                    started = nil
                }
            }
        case .calculator:
            if (25..<377).contains(x), (312..<696).contains(y) {
                let col = (x - 25) / 88
                let row = (y - 312) / 96
                calc.key(Calculator.at(row * 4 + col))
            }
        case .palette:
            if (30..<372).contains(x), (265..<565).contains(y) { theme = (y - 265) / 100 }
        default: break
        }
    }

    mutating func serial(_ key: Int, now: UInt64) {
        switch key {
        case 104: page = .home // h
        case 108: page = .asleep // l
        case 32: tap(110, 500, now: now)
        case 114: tap(300, 500, now: now)
        case 49...52 where page == .home: tap(63 + (key - 49) * 92, 640, now: now)
        case 49...51 where page == .palette: theme = key - 49
        default:
            if page != .calculator { return }
            switch key {
            case 48...57: calc.key(key - 48)
            case 99: calc.key(10)
            case 61, 13: calc.key(11)
            case 43: calc.key(12)
            case 45: calc.key(13)
            case 42: calc.key(14)
            case 47: calc.key(15)
            default: break
            }
        }
    }
}
