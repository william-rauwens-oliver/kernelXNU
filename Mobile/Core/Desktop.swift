@_silgen_name("icon_bytes") private func iconBytes() -> UnsafePointer<UInt8>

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

    private func icon(_ index: Int, _ center: Int, _ y: Int, day: Int = 0) {
        let start = iconBytes() + index * 64 * 64 * 4
        for row in 0..<64 {
            for col in 0..<64 {
                let p = (row * 64 + col) * 4
                let alpha = Int(start[p + 3])
                if alpha == 0 { continue }
                let dst = (y + row) * 402 + center - 32 + col
                let front = UInt32(start[p]) << 16 | UInt32(start[p + 1]) << 8 | UInt32(start[p + 2])
                pixels[dst] = front &+ mix(pixels[dst], 0, alpha + 1)
            }
        }
        if index == 0 {
            let count = day > 9 ? 2 : 1
            number(day, center + Int(glyph(48, .title)[8]) * count / 2, y + 51, .title, ink)
        }
    }

    private func digits(_ minutes: Int, _ x: Int, _ baseline: Int, _ face: Face) {
        let width = Int(glyph(48, face)[8]) * 2
        let gap = face == .display ? 8 : 4
        number(minutes / 60, x - gap, baseline, face, white, digits: 2)
        text(":", x, baseline, face, white)
        number(minutes % 60, x + gap + width, baseline, face, white, digits: 2)
    }

    private func smallText(_ memo: Memo, _ x: Int, _ y: Int, _ maxWidth: Int) {
        var next = x
        for i in 0..<memo.count {
            let c = memo.bytes[i]
            let advance = Int(glyph(c, .caption)[8])
            if next + advance > x + maxWidth - 10 {
                text("...", x + maxWidth - 6, y, .caption, muted)
                return
            }
            letter(c, next, y, .caption, white)
            next += advance
        }
    }

    private func home(_ state: Phone, _ utc: UInt32) {
        wallpaper(state.theme)
        let minutes = Int(utc / 60) % 1440
        let date = CivilDate(utc)
        if state.page == .asleep {
            box(189, 81, 24, 27, white, 12)
            box(193, 85, 16, 19, ink, 8)
            box(183, 94, 36, 26, white, 6)
            time(minutes, at: 228, face: .large)
            text("UTC", 201, 265, .caption, white)
            if state.timer.alert && !state.shell.quiet { text("Minuteur fini", 201, 637, .body, white) }
            text("Glisser ou toucher pour ouvrir", 201, 789, .body, white)
            box(139, 843, 124, 5, white, 3)
            return
        }
        // Status bar and two live widgets.
        digits(minutes, 50, 43, .caption)
        text("UTC", 102, 43, .caption, muted)
        text(state.shell.quiet ? "Silence" : "kernelXNU", 300, 43, .caption, white)
        for j in 0..<3 {
            box(357, 31 + j * 6, 22, 2, white, 1)
            box(j == 1 ? 369 : 361, 29 + j * 6, 6, 6, white, 3)
        }
        for column in 0..<2 {
            let x = 17 + 191 * column
            box(x, 86, 177, 170, white, 29, alpha: 62)
            box(x + 1, 87, 175, 168, ink, 28, alpha: 163)
        }
        box(36, 109, 18, 18, white, 9)
        box(38, 111, 14, 14, panel, 7)
        box(44, 113, 2, 6, white, 1)
        box(44, 117, 6, 2, white, 1)
        text("Horloge", 96, 124, .caption, white)
        digits(minutes, 105, 194, .display)
        number(date.day, 61, 230, .caption, white)
        text(date.label, 113, 230, .caption, white)
        box(228, 109, 18, 18, 0x68efd0, 9)
        box(233, 114, 8, 8, ink, 4)
        text("Rappels", 288, 124, .caption, white)
        number(state.shell.pending, 263, 194, .display, white)
        var first = -1
        for i in 0..<6 where state.shell.tasks[i].count > 0 && state.shell.completed & (1 << i) == 0 {
            first = i
            break
        }
        if first >= 0 {
            smallText(state.shell.tasks[first], 228, 230, 141)
        } else {
            text("Ajouter une tâche", 295, 230, .caption, white)
        }

        // Darken the bright wallpaper behind the first row of labels.
        for y in 292..<470 {
            box(0, y, 402, 1, ink, alpha: max(0, 83 - abs(380 - y)))
        }
        for i in 0..<12 {
            let x = 60 + (i % 4) * 94
            let y = 294 + (i / 4) * 118
            let title = Page.at(i).title
            box(x - 32, y + 3, 64, 64, ink, 16, alpha: 54)
            icon(i, x, y, day: date.day)
            text(title, x, y + 87, .caption, ink)
            text(title, x, y + 86, .caption, white)
            if i == 10 && state.timer.alert {
                box(x + 18, y - 5, 21, 21, 0xff384c, 10)
                text("1", x + 28, y + 11, .caption, white)
            }
        }
        if state.timer.deadline != nil {
            box(116, 658, 170, 36, ink, 18, alpha: 130)
            text("Minuteur", 173, 681, .caption, white)
            digits(Int((state.timer.remaining + 999) / 1000), 248, 681, .caption)
        }
        box(13, 727, 376, 118, white, 34, alpha: 52)
        box(14, 728, 374, 116, ink, 33, alpha: 86)
        for i in 0..<4 {
            let x = 60 + i * 94
            icon(i + 12, x, 740)
            text(Page.at(i + 12).title, x, 827, .caption, white)
        }
    }

    private func keyboard(_ tint: UInt32) {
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

    private func calendar(_ utc: UInt32, _ shift: Int, _ tint: UInt32) {
        let date = CivilDate(utc, shift: shift)
        text(date.label, 201, 156, .title, white)
        box(22, 206, 358, 74, panel, 23)
        text("<", 70, 253, .title, tint)
        number(date.year, 241, 253, .title, white, digits: 4)
        text(">", 332, 253, .title, tint)
        let days: StaticString = "LMMJVSD"
        for col in 0..<7 { letter(days.utf8Start[col], 41 + 51 * col, 338, .caption, muted) }
        for d in 1...CivilDate.days(date.month, date.year) {
            let cell = date.firstWeekday + d - 1
            let x = 48 + 51 * (cell % 7)
            let y = 392 + 51 * (cell / 7)
            if d == date.day { box(x - 20, y - 27, 41, 41, tint, 20) }
            number(d, x + (d > 9 ? 13 : 6), y, .body, d == date.day ? ink : white)
        }
        text("Toucher l'année pour revenir au mois actuel", 201, 712, .caption, muted)
    }

    private func tools(_ state: Phone, _ utc: UInt32, _ tint: UInt32) {
        let s = state.shell
        if state.page != .calendar && state.page != .search {
            text(state.page == .editor ? "Modifier le rappel" : state.page.title, 201, 154, .title, white)
        }
        switch state.page {
        case .calendar: calendar(utc, s.month, tint)
        case .editor, .search:
            let y = state.page == .search ? 118 : 217
            box(16, y, 370, 60, panel, 18)
            if s.text.count == 0 {
                text(state.page == .search ? "Rechercher une app" : "Nom du rappel", 201, y + 37, .body, muted)
            } else {
                smallText(s.text, 34, y + 36, 340)
            }
            if state.page == .search {
                for i in 0..<4 {
                    let result = s.searchResult(i)
                    if result != .home {
                        text(result.title, 201, 238 + i * 54, .body, white)
                    } else if i == 0 {
                        text("Aucun résultat", 201, 274, .body, muted)
                    }
                }
            } else {
                text("22 caractères maximum", 201, 313, .caption, muted)
                text("Annuler", 100, 397, .body, white)
                text(s.text.count == 0 ? "Retirer" : "Enregistrer", 295, 397, .body, tint)
            }
            keyboard(tint)
        case .recent, .tasks:
            for i in 0..<6 {
                let y = 198 + i * 80
                if state.page == .recent {
                    let item = s.recentPage(i)
                    if item != .home {
                        box(22, y, 358, 70, panel, 20)
                        text(item.title, 201, y + 42, .body, white)
                        text(">", 349, y + 42, .body, muted)
                    } else if i == 0 {
                        text("Aucune app récente", 201, 412, .body, muted)
                    }
                } else {
                    box(22, y, 358, 70, panel, 20)
                    if s.tasks[i].count == 0 {
                        text("+  Ajouter un rappel", 201, y + 42, .body, muted)
                    } else {
                        let done = s.completed & (1 << i) != 0
                        box(42, y + 22, 26, 26, done ? 0x58ecc2 : muted, 13)
                        box(45, y + 25, 20, 20, panel, 10)
                        if done { box(49, y + 29, 12, 12, 0x58ecc2, 6) }
                        smallText(s.tasks[i], 85, y + 41, 277)
                    }
                }
            }
        case .sketch:
            box(21, 205, 360, 360, white)
            for i in 0..<1600 where s.sketch[i / 8] & (1 << (i % 8)) != 0 {
                box(21 + (i % 40) * 9, 205 + (i / 40) * 9, 9, 9, 0x303d77)
            }
            box(25, 606, 167, 72, s.erasing ? panel : tint, 30)
            box(210, 606, 167, 72, s.erasing ? tint : panel, 30)
            text("Stylo", 108, 649, .body, s.erasing ? white : ink)
            text("Gomme", 293, 649, .body, s.erasing ? ink : white)
        case .files:
            for i in 0..<3 {
                box(22, 223 + i * 90, 358, 78, panel, 24)
                text(
                    i == 0 ? "Notes.txt" : (i == 1 ? "Rappels.txt" : "Croquis"), 180, 269 + i * 90, .body, white
                )
                text(">", 348, 269 + i * 90, .body, tint)
            }
            text(
                state.hasStorage ? "Stockage local  /  VirtIO" : "Mémoire temporaire", 201, 538, .caption, muted
            )
        case .controls, .settings:
            text("Luminosité", 201, 213, .body, white)
            for i in 0..<6 { box(27 + i * 59, 236, 53, 35, i < 6 - s.dim ? white : panel, 9) }
            for i in 0..<4 {
                let y = 315 + i * 95
                box(21, y, 360, 80, panel, 22)
                let label: StaticString =
                    i == 0
                    ? (s.quiet ? "Bannières masquées" : "Bannières actives")
                    : (i == 1 ? "Fond d'écran" : (i == 2 ? "Informations" : "Verrouiller"))
                text(label, 186, y + 47, .body, white)
                if i == 0 {
                    box(326, y + 31, 18, 18, s.quiet ? muted : 0x57e3aa, 9)
                } else {
                    text(">", 336, y + 47, .body, tint)
                }
            }
        default: break
        }
    }

    private func memo(_ note: Memo, _ tint: UInt32) {
        text("Notes", 201, 157, .title, white)
        box(14, 195, 374, 207, panel, 24)
        for i in 0..<note.count {
            letter(note.bytes[i], 35 + i % 16 * 21, 224 + i / 16 * 31, .body, white)
        }
        if note.count < 96 { box(35 + note.count % 16 * 21, 206 + note.count / 16 * 31, 2, 23, tint) }
        keyboard(tint)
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
        text("Remise à 0", 289, 507, .body, white)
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
            text("Accueil", 51, 59, .caption, tint)
            text("kernelXNU", 201, 59, .caption, muted)
            text("Récents", 349, 59, .caption, tint)
        }
        switch state.page {
        case .asleep, .home: break
        case .memo: memo(state.memo, tint)
        case .timer, .clock: stopwatch(state, now, tint)
        case .calculator: calculator(state.calc, tint)
        case .alerts:
            text("Notifications", 201, 167, .title, white)
            box(26, 285, 350, 120, panel, 24)
            text("Minuteur", 201, 334, .body, tint)
            text(
                state.timer.alert ? "Terminé" : (state.timer.deadline == nil ? "Inactif" : "En cours"), 201,
                372, .body, white)
            box(26, 430, 350, 120, panel, 24)
            text("Rappels en attente", 201, 480, .body, tint)
            number(state.shell.pending, 208, 522, .body, white)
        case .palette:
            text("Fonds d'écran", 201, 167, .title, white)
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
            text("kernelXNU 0.3", 201, 292, .title, tint)
            text("QEMU ARM64", 201, 360, .body, white)
            text("Embedded Swift", 201, 405, .body, white)
            text("402 x 874", 201, 450, .body, white)
            text("XNU Boot Video", 201, 495, .body, white)
            text(state.hasStorage ? "VirtIO Disk" : "RAM", 201, 540, .body, white)
        default: tools(state, utc, tint)
        }
        if state.timer.alert && !state.shell.quiet && state.page != .asleep {
            box(34, 24, 334, 62, tint, 25)
            text("Minuteur fini", 201, 62, .body, ink)
        }
        if state.page != .home && state.page != .asleep {
            box(113, 756, 176, 56, white, 28, alpha: 36)
            text("Accueil", 201, 791, .body, white)
            box(139, 843, 124, 5, white, 3)
        }
        if state.shell.dim > 0 { box(0, 0, 402, 874, 0, alpha: state.shell.dim * 30) }
    }
}
