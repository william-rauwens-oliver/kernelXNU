extension Canvas {
    func accent(_ theme: Int) -> UInt32 {
        theme == 0 ? 0xffa38c : (theme == 1 ? 0x72eac6 : 0xe6a3ff)
    }

    private func time(_ seconds: Int, at y: Int, face: Face) {
        let width = Int(glyph(48, face)[8]) * 2
        let gap = face == .large ? 14 : 10
        number(seconds / 60 % 100, 201 - gap, y, face, white, digits: 2)
        text(":", 201, y, face, white)
        number(seconds % 60, 201 + gap + width, y, face, white, digits: 2)
    }

    private func icon(_ i: Int, _ x: Int, _ color: UInt32, _ name: StaticString) {
        box(x - 32, 608, 64, 64, color, 16)
        switch i {
        case 0:
            box(x - 19, 621, 38, 38, white, 19)
            box(x - 2, 627, 4, 15, ink, 2)
            box(x, 638, 11, 4, ink, 2)
            box(x - 1, 639, 3, 14, 0xff682f, 1)
        case 1:
            box(x - 16, 620, 32, 8, white, 3)
            for j in 0..<6 {
                box(x - 16 + j % 3 * 13, 635 + j / 3 * 13, 7, 7, j % 3 == 2 ? 0xffba57 : white, 3)
            }
        case 2:
            for j in 0..<3 {
                box(x - 19, 626 + j * 13, 38, 3, white, 1)
                box(x - 14 + j * 19 % 26, 622 + j * 13, 11, 11, white, 5)
            }
        default:
            box(x - 19, 621, 38, 38, white, 19)
            box(x - 3, 627, 6, 6, color, 3)
            box(x - 2, 637, 5, 16, color, 2)
        }
        text(name, x, 696, .caption, white)
    }

    private func home(_ state: Phone, _ utc: UInt32) {
        wallpaper(state.theme)
        let sleeping = state.page == .asleep
        text(sleeping ? "En veille" : "kernelXNU", 201, 99, .body, white)
        time(Int(utc / 60) % 1440, at: 188, face: .large)
        text("UTC", 201, 229, .caption, white)
        if sleeping {
            if state.timer.alert { text("Minuteur fini", 201, 637, .body, white) }
            text("Toucher pour ouvrir", 201, 788, .body, white)
            return
        }
        box(17, 484, 368, 88, ink, 30, alpha: 135)
        box(139, 505, 1, 46, white, alpha: 64)
        box(262, 505, 1, 46, white, alpha: 64)
        box(68, 502, 20, 20, white, 10)
        box(71, 505, 14, 14, ink, 7)
        box(75, 497, 6, 3, white, 1)
        for i in 0..<3 { box(190, 501 + i * 8, i == 2 ? 16 : 23, 3, white, 1) }
        box(315, 500, 18, 20, white, 8)
        box(311, 517, 26, 4, white, 2)
        box(321, 523, 6, 3, white, 1)
        if state.timer.alert { box(330, 494, 10, 10, 0xff385a, 5) }
        text("Minuteur", 78, 550, .caption, white)
        text("Notes", 201, 550, .caption, white)
        text("Alertes", 324, 550, .caption, white)
        box(17, 588, 368, 130, white, 34, alpha: 36)
        icon(0, 63, 0x151a25, "Chrono")
        icon(1, 155, 0x30374c, "Calcul")
        icon(2, 247, 0x8462ea, "Fonds")
        icon(3, 339, 0x348bff, "Infos")
    }

    private func memo(_ note: Memo, _ tint: UInt32) {
        text("Notes", 201, 157, .title, white)
        box(14, 195, 374, 207, panel, 24)
        for i in 0..<note.count {
            letter(note.bytes[i], 35 + i % 16 * 21, 224 + i / 16 * 31, .body, white)
        }
        if note.count < 96 { box(35 + note.count % 16 * 21, 206 + note.count / 16 * 31, 2, 23, tint) }
        for i in 0..<40 {
            let code = Memo.keys.utf8Start[i]
            let x = 12 + i % 10 * 38
            let y = 432 + i / 10 * 56
            box(x, y, 35, 51, panel, 11)
            letter(code, x + 17 - Int(glyph(code, .body)[8]) / 2, y + 33, .body, white)
        }
        box(12, 663, 239, 54, panel, 17)
        box(257, 663, 133, 54, tint, 17)
        text("Espace", 131, 697, .body, white)
        text("Effacer", 323, 697, .body, ink)
    }

    private func stopwatch(_ state: Phone, _ now: UInt64, _ tint: UInt32) {
        let timer = state.page == .timer
        let running = timer ? state.timer.deadline != nil : state.started != nil
        text(timer ? "Minuteur" : "Chrono", 201, 167, .title, white)
        if timer {
            time(Int((state.timer.remaining + 999) / 1000), at: 292, face: .large)
            if !running {
                box(30, 355, 165, 80, panel, 38)
                box(207, 355, 165, 80, panel, 38)
                text("-10 s", 112, 402, .body, white)
                text("+10 s", 289, 402, .body, white)
            }
        } else {
            let tenths = Int(state.elapsed(now) / 100)
            time(tenths / 10, at: 318, face: .large)
            text(".", 318, 318, .title, tint)
            number(tenths % 10, 351, 318, .title, tint)
        }
        box(30, 460, 165, 80, tint, 38)
        box(207, 460, 165, 80, panel, 38)
        text(running ? "Pause" : "Lancer", 112, 507, .body, ink)
        text("Remise a 0", 289, 507, .body, white)
    }

    private func calculator(_ calc: Calculator, _ tint: UInt32) {
        text("Calcul entier", 201, 146, .body, muted)
        if calc.error {
            text("Erreur", 201, 252, .title, tint)
        } else {
            number(calc.value, 360, 252, .display, white)
        }
        for i in 0..<16 {
            let x = 31 + i % 4 * 88
            let y = 322 + i / 4 * 96
            let key = Calculator.at(i)
            let selected = calc.operation == key && key >= 12
            box(x, y, 76, 76, selected ? white : (key >= 11 ? 0xff9825 : panel), 38)
            let symbols: StaticString = "0123456789C=+-x/"
            let code = symbols.utf8Start[key]
            letter(code, x + 38 - Int(glyph(code, .title)[8]) / 2, y + 49, .title, selected ? ink : white)
        }
    }

    func draw(_ state: Phone, now: UInt64, utc: UInt32) {
        let tint = accent(state.theme)
        if state.page == .home || state.page == .asleep {
            home(state, utc)
        } else {
            box(0, 0, 402, 874, ink)
            text("kernelXNU", 201, 65, .caption, muted)
        }
        switch state.page {
        case .asleep: return
        case .memo: memo(state.memo, tint)
        case .timer, .clock: stopwatch(state, now, tint)
        case .calculator: calculator(state.calc, tint)
        case .alerts:
            text("Notifications", 201, 167, .title, white)
            box(26, 285, 350, 120, panel, 24)
            text("Minuteur", 201, 334, .body, tint)
            text(
                state.timer.alert ? "Termine" : (state.timer.deadline == nil ? "Inactif" : "En cours"), 201,
                372, .body, white)
        case .palette:
            text("Fonds d'ecran", 201, 167, .title, white)
            for i in 0..<3 {
                let y = 270 + i * 100
                box(30, y, 342, 86, state.theme == i ? white : panel, 22)
                box(53, y + 21, 44, 44, accent(i), 22)
                let label: StaticString = i == 0 ? "Aurore" : (i == 1 ? "Lagon" : "Iris")
                text(label, 212, y + 50, .body, state.theme == i ? ink : white)
            }
        case .system:
            text("Informations", 201, 167, .title, white)
            box(26, 230, 350, 370, panel, 28)
            text("kernelXNU 0.2", 201, 292, .title, tint)
            text("QEMU ARM64", 201, 360, .body, white)
            text("Embedded Swift", 201, 405, .body, white)
            text("402 x 874", 201, 450, .body, white)
            text("XNU Boot Video", 201, 495, .body, white)
            text(state.hasStorage ? "VirtIO Disk" : "RAM", 201, 540, .body, white)
        case .home: break
        }
        if state.timer.alert {
            box(34, 24, 334, 62, tint, 25)
            text("Minuteur fini", 201, 62, .body, ink)
        }
        box(113, 756, 176, 56, white, 28, alpha: 36)
        text(state.page == .home ? "Veille" : "Accueil", 201, 791, .body, white)
    }
}
