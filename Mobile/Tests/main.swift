var phone = Phone()
func tap(_ x: Int, _ y: Int, _ time: UInt64 = 0) { phone.tap(x, y, now: time) }

tap(-1, 620)
tap(402, 620)
precondition(phone.page == .home)
tap(154, 330)
tap(100, 495, 1_000)
tap(201, 775)
precondition(phone.elapsed(2_050) == 1_050)
tap(154, 330)
tap(110, 510, 3_120)
precondition(phone.elapsed(9_000) == 2_120)
tap(230, 510, 9_000)
precondition(phone.elapsed(9_001) == 0)
tap(201, 775)
tap(248, 330)
precondition(phone.page == .calculator)
for (x, y) in [(157, 552), (333, 648), (245, 552), (245, 648)] { tap(x, y) }
precondition(phone.calc.value == 5)
func typeKeys(_ s: String) {
    for k in s.utf8 { phone.serial(Int(k), now: 0) }
}
typeKeys("c7-9=")
precondition(phone.calc.value == -2)
typeKeys("*4=")
precondition(phone.calc.value == -8)
typeKeys("/3=")
precondition(phone.calc.value == -2)
typeKeys("/0=")
precondition(phone.calc.error)
typeKeys("c99999999*99999999=")
precondition(phone.calc.error)
typeKeys("c12+-5=")
precondition(phone.calc.value == 7 && !phone.calc.error)
typeKeys("h32h")
precondition(phone.theme == 1 && phone.page == .home)
tap(343, 786)
precondition(phone.page == .asleep)
tap(93, 120)
precondition(phone.page == .home)

let count = Canvas.width * Canvas.height
var pixels = [UInt32](repeating: .max, count: count + 2)
for page in UInt8(0)...17 {
    phone.page = Page(rawValue: page)!
    for theme in 0...2 {
        phone.theme = theme
        pixels.withUnsafeMutableBufferPointer {
            Canvas(pixels: $0.baseAddress! + 1).draw(phone, now: 1_000, utc: 86_399)
        }
        precondition(pixels[0] == .max && pixels[count + 1] == .max)
        precondition(!pixels[1...count].contains(.max))
    }
}
print("Clock, calculator, navigation and framebuffer tests passed")

phone = Phone()
typeKeys("ht")
tap(100, 393)
precondition(phone.timer.duration == 50_000)
tap(100, 500, 5_000)
tap(100, 500, 20_000)
precondition(phone.timer.remaining == 35_000)
tap(100, 500, 80_000)
typeKeys("h2")
precondition(!phone.timer.tick(114_999))
precondition(phone.timer.tick(115_000) && !phone.timer.tick(115_001))
precondition(phone.timer.alert && phone.page == .calculator)
tap(100, 40, 115_002)
precondition(phone.page == .timer && !phone.timer.alert)
print("Timer pause, resume, delivery and dismissal passed")

typeKeys("hmhello")
precondition(phone.memo.count == 5 && phone.memo.bytes[0] == 72)
typeKeys(String(repeating: "A", count: 120))
precondition(phone.memo.count == 96)
tap(320, 688)
precondition(phone.memo.count == 95 && phone.memo.bytes[95] == 0)
phone.serial(27, now: 0)
precondition(phone.page == .home)

phone = Phone()
for i in 0..<16 {
    let x = 60 + (i % 4) * 94
    let y = i < 12 ? 322 + (i / 4) * 118 : 774
    tap(x, y)
    precondition(phone.page == Page.at(i))
    tap(200, 788)
    precondition(phone.page == .home)
}
precondition(CivilDate(0).firstWeekday == 3)
let leap = CivilDate(1_709_164_800)
precondition(leap.day == 29 && leap.month == 2 && leap.year == 2024)
precondition(CivilDate.days(2, 2100) == 28)
tap(270, 150)
tap(160, 226)
typeKeys("tester")
phone.confirmText()
precondition(phone.shell.pending == 1)
tap(54, 225)
precondition(phone.shell.pending == 0)
tap(200, 788)
tap(60, 779)
typeKeys("roqu")
phone.confirmText()
precondition(phone.page == .sketch)
phone.shell.paint(24, 208)
precondition(phone.shell.sketch[0] == 1)
tap(286, 642)
phone.shell.paint(24, 208)
precondition(phone.shell.sketch[0] == 0)
print("All launch targets, calendar, reminders, search and drawing passed")
