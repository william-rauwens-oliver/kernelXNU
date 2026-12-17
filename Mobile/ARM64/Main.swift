@_silgen_name("put_byte") func put(_ byte: UInt8)
@_silgen_name("get_byte") func get() -> Int32
@_silgen_name("millis") func millis() -> UInt64
@_silgen_name("seconds_utc") func secondsUTC() -> UInt32
@_silgen_name("display_start") func display(_ width: UInt32, _ height: UInt32) -> UnsafeMutablePointer<UInt32>?

@_silgen_name("tablet_start") func tabletStart() -> Int32
@_silgen_name("keyboard_poll") func keyboardPoll() -> Int32
@_silgen_name("tablet_poll") func tabletPoll() -> Int32

@_silgen_name("load_preferences") func loadPreferences() -> Int32
@_silgen_name("save_preferences") func savePreferences(_ theme: UInt8, _ count: UInt8) -> Int32
@_silgen_name("read_memo") func readMemo(_ index: UInt32) -> UInt8
@_silgen_name("stage_character") func stageCharacter(_ index: UInt32, _ c: UInt8)

@_silgen_name("idle_start") func idleStart()
@_silgen_name("idle_until_tick") func idleUntilTick()

@_silgen_name("present_frame") func presentFrame()
@_silgen_name("read_extension") func readExtra(_ index: UInt32) -> UInt8
@_silgen_name("stage_extension") func stageExtra(_ index: UInt32, _ value: UInt8)

extension Launcher {
    mutating func restore() {
        guard readExtra(0) == 1 else { return }
        dim = min(5, Int(readExtra(1)))
        quiet = readExtra(2) == 1
        completed = readExtra(3)
        for i in 0..<6 {
            for j in 0..<22 {
                let c = readExtra(UInt32(4 + i * 22 + j))
                if c == 0 { break }
                tasks[i].input(c)
            }
        }
        for i in 0..<200 { sketch[i] = readExtra(UInt32(136 + i)) }
    }

    func stage() {
        stageExtra(0, 1)
        stageExtra(1, UInt8(dim))
        stageExtra(2, quiet ? 1 : 0)
        stageExtra(3, completed)
        for i in 0..<6 {
            for j in 0..<22 { stageExtra(UInt32(4 + i * 22 + j), tasks[i].bytes[j]) }
        }
        for i in 0..<200 { stageExtra(UInt32(136 + i), sketch[i]) }
    }
}

func logLine(_ text: StaticString) {
    for i in 0..<text.utf8CodeUnitCount { put(text.utf8Start[i]) }
    put(13)
    put(10)
}

@_cdecl("swift_main")
public func swiftMain() {
    logLine("kernelXNU / Embedded Swift / ARM64")
    guard let buffer = display(402, 874) else {
        logLine("RAMFB ERROR")
        return
    }
    logLine("RAMFB OK")
    if tabletStart() != 0 { logLine("TABLET OK") }
    let canvas = Canvas(pixels: buffer)
    var phone = Phone()
    let saved = loadPreferences()
    if saved >= 0 {
        phone.hasStorage = true
        phone.theme = Int(saved)
        for i in 0..<96 {
            let c = readMemo(UInt32(i))
            if c == 0 { break }
            phone.memo.input(c)
        }
        phone.shell.restore()
        logLine("PREFERENCES OK")
    }
    idleStart()
    var next: UInt64 = 0
    var savedRevision: UInt32 = 0
    var startX = 0
    var startY = 0
    var lastX = 0
    var lastY = 0
    var drawing = false
    while true {
        let now = millis()
        let previousTheme = phone.theme
        let revision = phone.memo.revision
        let expired = phone.timer.tick(now)
        let serial = get()
        let key = serial < 0 ? keyboardPoll() : serial
        if key >= 0 { phone.serial(Int(key), now: now) }
        let event = tabletPoll()
        let phase = event >> 28
        if event >= 0 {
            let x = Int(event & 0xffff)
            let y = Int((event >> 16) & 0xfff)
            if phase == 1 {
                startX = x
                startY = y
                lastX = x
                lastY = y
                drawing = phone.page == .sketch && (21..<381).contains(x) && (205..<565).contains(y)
            }
            if drawing {
                let steps = max(1, max(abs(x - lastX), abs(y - lastY)) / 3)
                for step in 0...steps {
                    phone.shell.paint(lastX + (x - lastX) * step / steps, lastY + (y - lastY) * step / steps)
                }
                lastX = x
                lastY = y
                if phase == 3 { drawing = false }
            } else if phase == 3 {
                let dx = x - startX
                let dy = y - startY
                if max(abs(dx), abs(dy)) > 45 {
                    phone.swipe(dx, dy, fromX: startX, fromY: startY)
                } else {
                    phone.tap(x, y, now: now)
                }
            }
        }
        if phone.hasStorage && !drawing
            && (phone.theme != previousTheme || phone.memo.revision != revision
                || phone.shell.revision != savedRevision)
        {
            for i in 0..<phone.memo.count { stageCharacter(UInt32(i), phone.memo.bytes[i]) }
            phone.shell.stage()
            phone.hasStorage = savePreferences(UInt8(phone.theme), UInt8(phone.memo.count)) == 0
            savedRevision = phone.shell.revision
            if !phone.hasStorage { logLine("PREFERENCES ERROR") }
        }
        if now >= next || key >= 0 || phase == 3 || (drawing && event >= 0) || expired {
            canvas.draw(phone, now: now, utc: secondsUTC())
            presentFrame()
            next = now + (phone.page == .clock && phone.started != nil ? 100 : 1000)
            if key >= 0 || phase == 3 {
                let page = phone.page.rawValue
                if page >= 10 { put(48 + page / 10) }
                put(48 + page % 10)
                put(10)
            }
        }
        if key < 0 && event < 0 { idleUntilTick() }
    }
}
