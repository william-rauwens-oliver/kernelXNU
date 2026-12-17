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
