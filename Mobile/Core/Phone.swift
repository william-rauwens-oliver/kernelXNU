// No Foundation or host APIs here. Both targets use the same event loop state.
enum Page: UInt8 {
    case home, clock, calculator, palette, system, asleep, timer, alerts, memo
    case calendar, tasks, sketch, files, settings, search, recent, controls, editor
}

struct Calculator {
    var value = 0
    var subtotal = 0
    var operation = 0
    var replace = true
    var error = false

    // 0...9, 10 clear, 11 =, 12 +, 13 -, 14 multiply, 15 divide
    mutating func key(_ key: Int) {
        if key == 10 {
            self = Calculator()
            return
        }
        guard !error else { return }
        if key < 10 {
            if replace {
                value = 0
                replace = false
            }
            if value <= 9_999_999 { value = value * 10 + key }
            return
        }
        if operation != 0 && !replace {
            switch operation {
            case 12: value = subtotal + value
            case 13: value = subtotal - value
            case 14: value = subtotal * value
            default:
                if value == 0 {
                    error = true
                    return
                }
                value = subtotal / value
            }
            if value.magnitude > 99_999_999 {
                error = true
                return
            }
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
    var shell = Launcher()
    var timer = Countdown()
    var memo = Memo()
    var hasStorage = false
    var theme = 0
    var calc = Calculator()
    var started: UInt64?
    var accumulated: UInt64 = 0

    func elapsed(_ now: UInt64) -> UInt64 {
        accumulated + (started.map { now >= $0 ? now - $0 : 0 } ?? 0)
    }

    mutating func tap(_ x: Int, _ y: Int, now: UInt64) {
        guard x >= 0, x < 402, y >= 0, y < 874 else { return }
        if page == .asleep {
            page = .home
            return
        }
        if timer.alert && !shell.quiet && y < 98 {
            timer.alert = false
            page = .timer
            return
        }
        if page == .home {
            if let target = shell.homeTarget(x, y) {
                if y < 652 || y > 708 || timer.deadline != nil { open(target) }
            }
            return
        }
        if y >= 750 || (y < 95 && x < 90) {
            open(.home)
            return
        }
        if y < 95 && x > 312 {
            open(.recent)
            return
        }
        switch page {
        case .memo: memo.tap(x, y)
        case .timer:
            if (350..<440).contains(y), timer.deadline == nil {
                timer.adjust(x < 201 ? -10 : 10)
            } else if (460..<540).contains(y) {
                if x < 201 { timer.toggle(now) } else { timer.reset() }
            }
        case .alerts:
            if (285..<405).contains(y) {
                timer.alert = false
                open(.timer)
            }
            if (430..<550).contains(y) { open(.tasks) }

        case .clock:
            if (460..<540).contains(y) {
                if (30..<195).contains(x) {
                    if started == nil {
                        started = now
                    } else {
                        accumulated = elapsed(now)
                        started = nil
                    }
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
        default: handleTool(x, y)
        }
    }

    mutating func serial(_ key: Int, now: UInt64) {
        if (page == .search || page == .editor) && key != 27 {
            if key == 13 || key == 10 {
                confirmText()
            } else if (0...127).contains(key) {
                shell.type(UInt8(key))
            }
            return
        }
        if page == .memo && key != 27 {
            if (0...127).contains(key) { memo.input(UInt8(key)) }
            return
        }
        switch key {
        case 109: open(.memo)
        case 27, 104: open(.home)  // h
        case 108: page = .asleep  // l
        case 116: open(.timer)
        case 110: open(.alerts)
        case 32: tap(110, 500, now: now)
        case 114: tap(300, 500, now: now)
        case 49...52 where page == .home: open(Page(rawValue: UInt8(key - 48)) ?? .home)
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

extension Page {
    // Shared layout order for drawing, hit testing, search and recent tools.
    static func at(_ index: Int) -> Page {
        switch index {
        case 0: return .calendar
        case 1: return .clock
        case 2: return .calculator
        case 3: return .timer
        case 4: return .memo
        case 5: return .tasks
        case 6: return .sketch
        case 7: return .files
        case 8: return .system
        case 9: return .palette
        case 10: return .alerts
        case 11: return .settings
        case 12: return .search
        case 13: return .recent
        case 14: return .controls
        default: return .asleep
        }
    }
    var title: StaticString {
        switch self {
        case .calendar: return "Calendrier"
        case .clock: return "Chrono"
        case .calculator: return "Calcul"
        case .timer: return "Minuteur"
        case .memo: return "Notes"
        case .tasks: return "Rappels"
        case .sketch: return "Croquis"
        case .files: return "Fichiers"
        case .system: return "Console"
        case .palette: return "Fonds"
        case .alerts: return "Alertes"
        case .settings: return "Réglages"
        case .search: return "Recherche"
        case .recent: return "Récents"
        case .controls: return "Commandes"
        case .asleep: return "Verrouiller"
        default: return "Accueil"
        }
    }
}

struct CivilDate {
    var year = 1970
    var month = 1
    var day = 1
    var firstWeekday = 3  // Monday is zero.
    static func days(_ month: Int, _ year: Int) -> Int {
        switch month {
        case 2: return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }
    init(_ unix: UInt32, shift: Int = 0) {
        var rest = Int(unix) / 86400
        while rest >= Self.days(month, year) {
            rest -= Self.days(month, year)
            advance(1)
        }
        day = rest + 1
        for _ in 0..<abs(shift) { advance(shift < 0 ? -1 : 1) }
        if shift != 0 { day = 0 }
    }
    private mutating func advance(_ direction: Int) {
        if direction == 1 { firstWeekday = (firstWeekday + Self.days(month, year)) % 7 }
        month += direction
        if month > 12 {
            month = 1
            year += 1
        }
        if month == 0 {
            month = 12
            year -= 1
        }
        if direction < 0 { firstWeekday = (firstWeekday + 35 - Self.days(month, year)) % 7 }
    }
    var label: StaticString {
        switch month {
        case 1: return "Janvier"
        case 2: return "Février"
        case 3: return "Mars"
        case 4: return "Avril"
        case 5: return "Mai"
        case 6: return "Juin"
        case 7: return "Juillet"
        case 8: return "Août"
        case 9: return "Septembre"
        case 10: return "Octobre"
        case 11: return "Novembre"
        default: return "Décembre"
        }
    }
}

struct Launcher {
    #if KERNEL_ARM64
        var tasks = InlineArray<6, Memo>(repeating: Memo())
        var sketch = InlineArray<200, UInt8>(repeating: 0)
    #else
        var tasks = [Memo](repeating: Memo(), count: 6)
        var sketch = [UInt8](repeating: 0, count: 200)
    #endif
    var completed: UInt8 = 0
    var revision: UInt32 = 0
    var dim = 0
    var quiet = false
    var month = 0
    var editing = 0
    var text = Memo()
    var erasing = false
    var recent: UInt64 = 0
    var pending: Int {
        var count = 0
        for i in 0..<6 where tasks[i].count > 0 && completed & (1 << i) == 0 { count += 1 }
        return count
    }
    func homeTarget(_ x: Int, _ y: Int) -> Page? {
        if y < 70 { return x < 201 ? .alerts : .controls }
        if (652..<708).contains(y) && (114..<288).contains(x) { return .timer }
        if (85..<256).contains(y) { return x < 201 ? .clock : .tasks }
        guard (13..<389).contains(x) else { return nil }
        let col = (x - 13) / 94
        if (285..<639).contains(y), (y - 285) % 118 < 104 { return Page.at((y - 285) / 118 * 4 + col) }
        if (731..<851).contains(y) { return Page.at(12 + col) }
        return nil
    }
    mutating func remember(_ item: Page) {
        var list = UInt64(item.rawValue)
        var filled = 1
        for i in 0..<6 {
            let code = (recent >> (8 * i)) & 255
            if code != 0 && code != UInt64(item.rawValue) && filled < 6 {
                list |= code << (8 * filled)
                filled += 1
            }
        }
        recent = list
    }
    func recentPage(_ i: Int) -> Page {
        Page(rawValue: UInt8(truncatingIfNeeded: recent >> (8 * i))) ?? .home
    }
    func searchResult(_ slot: Int) -> Page {
        var match = 0
        for i in 0..<12 {
            let title: StaticString = i == 11 ? "Reglages" : Page.at(i).title
            let length = title.utf8CodeUnitCount
            if text.count > length { continue }
            for start in 0...(length - text.count) {
                var ok = true
                for j in 0..<text.count {
                    let c = title.utf8Start[start + j]
                    if (c >= 97 ? c - 32 : c) != text.bytes[j] {
                        ok = false
                        break
                    }
                }
                if ok {
                    if match == slot { return Page.at(i) }
                    match += 1
                    break
                }
            }
        }
        return .home
    }
    mutating func type(_ key: UInt8) {
        if text.count < 22 || key == 8 || key == 127 { text.input(key) }
    }
    mutating func paint(_ x: Int, _ y: Int) {
        guard (21..<381).contains(x), (205..<565).contains(y) else { return }
        let bit = (y - 205) / 9 * 40 + (x - 21) / 9
        let mask: UInt8 = 1 << (bit % 8)
        let old = sketch[bit / 8]
        sketch[bit / 8] = erasing ? old & ~mask : old | mask
        if old != sketch[bit / 8] { revision &+= 1 }
    }
}

extension Phone {
    mutating func open(_ target: Page) {
        if target == .search { shell.text = Memo() }
        if target == .calendar { shell.month = 0 }
        if target == .editor { shell.text = shell.tasks[shell.editing] }
        for i in 0..<12 where Page.at(i) == target { shell.remember(target) }
        page = target
    }
    mutating func confirmText() {
        if page == .search {
            let result = shell.searchResult(0)
            if result != .home { open(result) }
        } else if page == .editor {
            let i = shell.editing
            shell.tasks[i] = shell.text
            shell.completed &= ~(1 << i)
            shell.revision &+= 1
            open(.tasks)
        }
    }
    mutating func handleTool(_ x: Int, _ y: Int) {
        switch page {
        case .calendar:
            if (200..<290).contains(y) {
                shell.month = x < 120 ? max(-120, shell.month - 1) : (x > 282 ? min(120, shell.month + 1) : 0)
            }
        case .tasks, .recent:
            guard (195..<675).contains(y) else { return }
            let i = (y - 195) / 80
            if page == .recent {
                let item = shell.recentPage(i)
                if item != .home { open(item) }
            } else if x < 94 && shell.tasks[i].count > 0 {
                shell.completed ^= 1 << i
                shell.revision &+= 1
            } else {
                shell.editing = i
                open(.editor)
            }
        case .search, .editor:
            if page == .search && (205..<421).contains(y) {
                let item = shell.searchResult((y - 205) / 54)
                if item != .home { open(item) }
            } else if (355..<425).contains(y) && page == .editor {
                if x < 201 { open(.tasks) } else { confirmText() }
            } else if (11..<391).contains(x) && (430..<654).contains(y) {
                shell.type(Memo.keys.utf8Start[(y - 430) / 56 * 10 + (x - 11) / 38])
            } else if (660..<720).contains(y) {
                shell.type(x < 257 ? 32 : 8)
            }
        case .sketch:
            if (600..<690).contains(y) { shell.erasing = x > 201 } else { shell.paint(x, y) }
        case .files:
            if (220..<490).contains(y) {
                switch (y - 220) / 90 {
                case 0: open(.memo)
                case 1: open(.tasks)
                default: open(.sketch)
                }
            }
        case .settings, .controls:
            if (205..<295).contains(y) {
                shell.dim = 5 - min(5, max(0, (x - 24) / 59))
            } else if (315..<395).contains(y) {
                shell.quiet.toggle()
            } else if (410..<490).contains(y) {
                open(.palette)
            } else if (505..<585).contains(y) {
                open(.system)
            } else if (600..<680).contains(y) {
                open(.asleep)
            }
            shell.revision &+= 1
        default: break
        }
    }
    mutating func swipe(_ dx: Int, _ dy: Int, fromX x: Int, fromY y: Int) {
        if page == .asleep {
            if dy < -45 { open(.home) }
        } else if dy < -50 {
            open(page == .home ? .recent : .home)
        } else if dy > 50 {
            if y < 100 { open(x > 201 ? .controls : .alerts) } else if page == .home { open(.search) }
        } else if dx > 65 {
            open(.home)
        }
    }
}
