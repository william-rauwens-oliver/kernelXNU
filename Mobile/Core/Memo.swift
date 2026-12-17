// Fixed capacity keeps the note usable before the kernel has a heap.
struct Memo {
    #if KERNEL_ARM64
        var bytes = InlineArray<96, UInt8>(repeating: 0)
    #else
        var bytes = [UInt8](repeating: 0, count: 96)
    #endif
    private(set) var count = 0
    private(set) var revision: UInt32 = 0
    static let keys: StaticString = "1234567890AZERTYUIOPQSDFGHJKLMWXCVBN.-+/"
    mutating func input(_ key: UInt8) {
        if key == 8 || key == 127 {
            guard count > 0 else { return }
            count -= 1
            bytes[count] = 0
        } else {
            guard count < 96 else { return }
            let upper = (97...122).contains(key) ? key - 32 : key
            guard upper == 32 || (43...57).contains(upper) && upper != 44 || (65...90).contains(upper) else {
                return
            }
            bytes[count] = upper
            count += 1
        }
        revision &+= 1
    }
    mutating func tap(_ x: Int, _ y: Int) {
        if (11..<391).contains(x) && (430..<654).contains(y) {
            input(Self.keys.utf8Start[(y - 430) / 56 * 10 + (x - 11) / 38])
        } else if (660..<720).contains(y) {
            input(x < 257 ? 32 : 8)
        }
    }
}

extension Canvas {
    func memo(_ note: Memo, tint: UInt32) {
        text("BLOC-NOTES", 201, 148, 3, tint)
        box(14, 195, 374, 207, panel, 18)
        for i in 0..<note.count {
            letter(note.bytes[i], 35 + i % 16 * 21, 210 + i / 16 * 31, 3, white)
        }
        if note.count < 96 { box(35 + note.count % 16 * 21, 210 + note.count / 16 * 31, 3, 22, tint) }
        for i in 0..<40 {
            let x = 12 + i % 10 * 38
            let y = 432 + i / 10 * 56
            box(x, y, 35, 51, panel, 9)
            letter(Memo.keys.utf8Start[i], x + 10, y + 15, 3, white)
        }
        box(12, 663, 239, 54, panel, 12)
        box(257, 663, 133, 54, tint, 12)
        text("ESPACE", 131, 682, 2, white)
        text("EFFACER", 323, 682, 2, ink)
    }
}
