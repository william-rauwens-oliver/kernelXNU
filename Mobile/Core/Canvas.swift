// Freestanding XRGB8888 renderer. The host tests link the same immutable atlases.
@_silgen_name("font_bytes") private func fontBytes() -> UnsafePointer<UInt8>
@_silgen_name("wallpaper_bytes") private func wallpaperBytes() -> UnsafePointer<UInt8>

enum Face: Int {
    case caption, body, title, display, large
}

struct Canvas {
    let pixels: UnsafeMutablePointer<UInt32>
    private let font = fontBytes()
    static let width = 402
    static let height = 874
    let white: UInt32 = 0xffffff
    let ink: UInt32 = 0x12192d
    let panel: UInt32 = 0x282e45
    let muted: UInt32 = 0xbfc6db

    func mix(_ a: UInt32, _ b: UInt32, _ opacity: Int) -> UInt32 {
        let f = UInt32(opacity)
        let g = 256 - f
        let rb: UInt32 = 0xff00ff
        let green: UInt32 = 0x00ff00
        return (((a & rb) * g + (b & rb) * f) >> 8 & rb)
            | (((a & green) * g + (b & green) * f) >> 8 & green)
    }

    func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ color: UInt32, _ radius: Int = 0, alpha: Int = 256) {
        let start = max(0, y)
        let end = min(y + h, Self.height)
        guard end > start else { return }
        for row in start..<end {
            let dy = max(0, radius - min(row - y, y + h - 1 - row) - 1)
            var inset = 0
            while inset < radius && (radius - inset) * (radius - inset) + dy * dy > radius * radius {
                inset += 1
            }
            let left = max(0, x + inset)
            let right = min(Self.width, x + w - inset)
            if right > left {
                let base = row * Self.width
                for col in left..<right {
                    let i = base + col
                    pixels[i] = alpha == 256 ? color : mix(pixels[i], color, alpha)
                }
            }
        }
    }

    func wallpaper(_ theme: Int) {
        let base = wallpaperBytes() + min(2, max(0, theme)) * 201 * 437 * 3
        for row in 0..<437 {
            for col in 0..<201 {
                let i = (row * 201 + col) * 3
                let color = UInt32(base[i]) << 16 | UInt32(base[i + 1]) << 8 | UInt32(base[i + 2])
                let dst = (row * Self.width + col) * 2
                pixels[dst] = color
                pixels[dst + 1] = color
                pixels[dst + Self.width] = color
                pixels[dst + Self.width + 1] = color
            }
        }
    }

    // Nine-byte index records contain offset, dimensions, bearings and advance.
    func glyph(_ code: UInt8, _ face: Face) -> UnsafePointer<UInt8> {
        let slot = max(32, Int(code))
        return font + (face.rawValue * 224 + slot - 32) * 9
    }

    func letter(_ code: UInt8, _ x: Int, _ baseline: Int, _ face: Face, _ color: UInt32) {
        let record = glyph(code, face)
        let offset = Int(record[0]) + Int(record[1]) * 256 + Int(record[2]) * 65536
        let w = Int(record[4])
        let h = Int(record[5])
        let left = x + Int(Int8(bitPattern: record[6]))
        let top = baseline + Int(Int8(bitPattern: record[7]))
        for y in 0..<h where (0..<Self.height).contains(top + y) {
            for dx in 0..<w where (0..<Self.width).contains(left + dx) {
                let i = (top + y) * Self.width + left + dx
                let coverage = Int(font[offset + y * w + dx])
                if coverage > 0 { pixels[i] = mix(pixels[i], color, coverage + 1) }
            }
        }
    }

    // UI strings use ASCII and the Latin-1 subset of UTF-8.
    private func nextGlyph(_ s: StaticString, _ i: inout Int) -> UInt8 {
        let c = s.utf8Start[i]
        i += 1
        if c < 128 { return c }
        guard (c == 194 || c == 195) && i < s.utf8CodeUnitCount else { return 63 }
        let code = (c & 3) << 6 | (s.utf8Start[i] & 63)
        i += 1
        return code
    }

    func text(_ s: StaticString, _ center: Int, _ baseline: Int, _ face: Face, _ color: UInt32) {
        var width = 0
        var i = 0
        while i < s.utf8CodeUnitCount {
            width += Int(glyph(nextGlyph(s, &i), face)[8])
        }
        var x = center - width / 2
        i = 0
        while i < s.utf8CodeUnitCount {
            let code = nextGlyph(s, &i)
            letter(code, x, baseline, face, color)
            x += Int(glyph(code, face)[8])
        }
    }

    func number(_ value: Int, _ right: Int, _ baseline: Int, _ face: Face, _ color: UInt32, digits: Int = 1) {
        var n = value.magnitude
        var i = 0
        let cell = Int(glyph(48, face)[8])
        repeat {
            i += 1
            let code = 48 + UInt8(n % 10)
            let adjustment = (cell - Int(glyph(code, face)[8])) / 2
            letter(code, right - i * cell + adjustment, baseline, face, color)
            n /= 10
        } while n > 0 || i < digits
        if value < 0 { letter(45, right - (i + 1) * cell, baseline, face, color) }
    }
}
