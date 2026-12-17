@_silgen_name("put_byte") func put(_ byte: UInt8)
@_silgen_name("get_byte") func get() -> Int32
@_silgen_name("millis") func millis() -> UInt64
@_silgen_name("seconds_utc") func secondsUTC() -> UInt32
@_silgen_name("display_start") func display(_ width: UInt32, _ height: UInt32) -> UnsafeMutablePointer<UInt32>?

@_silgen_name("tablet_start") func tabletStart() -> Int32
@_silgen_name("tablet_poll") func tabletPoll() -> Int32

@_silgen_name("load_preferences") func loadPreferences() -> Int32
@_silgen_name("save_preferences") func savePreferences(_ theme: UInt8, _ count: UInt8) -> Int32
@_silgen_name("read_memo") func readMemo(_ index: UInt32) -> UInt8
@_silgen_name("stage_character") func stageCharacter(_ index: UInt32, _ c: UInt8)

@_silgen_name("idle_start") func idleStart()
@_silgen_name("idle_until_tick") func idleUntilTick()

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
        logLine("PREFERENCES OK")
    }
    idleStart()
    var next: UInt64 = 0
    while true {
        let now = millis()
        let previousTheme = phone.theme
        let revision = phone.memo.revision
        let expired = phone.timer.tick(now)
        let key = get()
        if key >= 0 { phone.serial(Int(key), now: now) }
        let tap = tabletPoll()
        if tap >= 0 {
            phone.tap(Int(tap & 0xffff), Int(tap >> 16), now: now)
        }
        if phone.hasStorage && (phone.theme != previousTheme || phone.memo.revision != revision) {
            for i in 0..<phone.memo.count { stageCharacter(UInt32(i), phone.memo.bytes[i]) }
            phone.hasStorage = savePreferences(UInt8(phone.theme), UInt8(phone.memo.count)) == 0
            if !phone.hasStorage { logLine("PREFERENCES ERROR") }
        }
        if now >= next || key >= 0 || tap >= 0 || expired {
            canvas.draw(phone, now: now, utc: secondsUTC(), hosted: false)
            next = now + (phone.page == .clock && phone.started != nil ? 100 : 1000)
            if key >= 0 || tap >= 0 {
                put(48 + phone.page.rawValue)
                put(10)
            }
        }
        if key < 0 && tap < 0 { idleUntilTick() }
    }
}
