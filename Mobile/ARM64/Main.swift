@_silgen_name("put_byte") func put(_ byte: UInt8)
@_silgen_name("get_byte") func get() -> Int32
@_silgen_name("millis") func millis() -> UInt64
@_silgen_name("seconds_utc") func secondsUTC() -> UInt32
@_silgen_name("display_start") func display(_ width: UInt32, _ height: UInt32) -> UnsafeMutablePointer<UInt32>?

@_silgen_name("tablet_start") func tabletStart() -> Int32
@_silgen_name("tablet_poll") func tabletPoll() -> Int32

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
    var next: UInt64 = 0
    while true {
        let now = millis()
        let key = get()
        if key >= 0 { phone.serial(Int(key), now: now) }
        let tap = tabletPoll()
        if tap >= 0 {
            phone.tap(Int(tap & 0xffff), Int(tap >> 16), now: now)
        }
        if now >= next || key >= 0 || tap >= 0 {
            canvas.draw(phone, now: now, utc: secondsUTC(), hosted: false)
            next = now + (phone.page == .clock && phone.started != nil ? 100 : 1000)
            if key >= 0 || tap >= 0 {
                put(48 + phone.page.rawValue)
                put(10)
            }
        }
    }
}
