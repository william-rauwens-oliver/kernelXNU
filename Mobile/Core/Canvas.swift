// The 402 x 874 canvas is XRGB8888. Text uses an original 5 x 7 pixel alphabet.
struct Canvas {
    let pixels: UnsafeMutablePointer<UInt32>
    static let width = 402
    static let height = 874
    let white: UInt32 = 0xfff6df
    let ink: UInt32 = 0x101524
    let panel: UInt32 = 0x252b42
    let muted: UInt32 = 0xa8b5d1

    func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ color: UInt32, _ radius: Int = 0) {
        let start = max(0, y), end = min(y + h, Self.height)
        guard end > start else { return }
        for row in start..<end {
            let dy = max(0, radius - min(row - y, y + h - 1 - row) - 1)
            var inset = 0
            while inset < radius && (radius-inset)*(radius-inset) + dy*dy > radius*radius { inset += 1 }
            let left = max(0, x + inset), right = min(Self.width, x + w - inset)
            if right > left {
                let base = row * Self.width
                for col in left..<right { pixels[base + col] = color }
            }
        }
    }

    func glyph(_ c: UInt8) -> UInt64 {
        switch c {
        case 65: return 0x0e11111f111111
        case 66: return 0x1e11111e11111e
        case 67: return 0x0f10101010100f
        case 68: return 0x1e11111111111e
        case 69: return 0x1f10101e10101f
        case 70: return 0x1f10101e101010
        case 71: return 0x0f10101311110f
        case 72: return 0x1111111f111111
        case 73: return 0x0e04040404040e
        case 74: return 0x0702020212120c
        case 75: return 0x11121418141211
        case 76: return 0x1010101010101f
        case 77: return 0x111b1515111111
        case 78: return 0x11191915131311
        case 79: return 0x0e11111111110e
        case 80: return 0x1e11111e101010
        case 81: return 0x0e11111115120d
        case 82: return 0x1e11111e141211
        case 83: return 0x0f10100e01011e
        case 84: return 0x1f040404040404
        case 85: return 0x1111111111110e
        case 86: return 0x11111111110a04
        case 87: return 0x1111111515150a
        case 88: return 0x11110a040a1111
        case 89: return 0x11110a04040404
        case 90: return 0x1f01020408101f
        case 48: return 0x0e11111111110e
        case 49: return 0x040c040404040e
        case 50: return 0x1e01010e10101f
        case 51: return 0x1e01010e01011e
        case 52: return 0x02060a121f0202
        case 53: return 0x1f10101e01011e
        case 54: return 0x0e10101e11110e
        case 55: return 0x1f010204080808
        case 56: return 0x0e11110e11110e
        case 57: return 0x0e11110f01010e
        case 58: return 0x00040400040400
        case 46: return 0x00000000000606
        case 43: return 0x0004041f040400
        case 45: return 0x0000001f000000
        case 61: return 0x00001f001f0000
        case 47: return 0x01010204081010
        default: return 0
        }
    }

    func letter(_ c: UInt8, _ x: Int, _ y: Int, _ size: Int, _ color: UInt32) {
        let bits = glyph(c)
        for row in 0..<7 {
            for col in 0..<5 where bits & (1 << ((6-row)*8 + 4-col)) != 0 {
                box(x + col*size, y + row*size, size, size, color)
            }
        }
    }

    func text(_ s: StaticString, _ center: Int, _ y: Int, _ size: Int, _ color: UInt32) {
        let n = s.utf8CodeUnitCount
        let x = center - (n*6-1)*size/2
        for i in 0..<n { letter(s.utf8Start[i], x + i*6*size, y, size, color) }
    }

    func number(_ value: Int, _ right: Int, _ y: Int, _ size: Int, _ color: UInt32, digits: Int = 1) {
        var n = value.magnitude, i = 0
        repeat {
            letter(48 + UInt8(n % 10), right - (i*6+5)*size, y, size, color)
            i += 1
            n /= 10
        } while n > 0 || i < digits
        if value < 0 { letter(45, right - (i*6+5)*size, y, size, color) }
    }
}
