import CoreGraphics
import Foundation

// Original vector symbols for the standalone guest. Render at 3x, then sample
// down to 64 points, with premultiplied alpha for the software compositor.
enum GuestIcons {
    static func export() throws {
        let colors: [(Int, Int)] = [
            (0xffffff, 0xe7eeff), (0x41495b, 0x0b0f18), (0x55647c, 0x151b29), (0xffb965, 0xf14b29),
            (0xffdb53, 0xf3a319), (0x82a8ff, 0x5d4ce2), (0xff94cb, 0x8e32c4), (0x7adfff, 0x1664f1),
            (0x3e596b, 0x0c1421), (0x7cead7, 0x0784ac), (0xff788e, 0xd8275a), (0xb4c2d8, 0x4a5569),
            (0x42d3ff, 0x1773f9), (0xff969c, 0xd94862), (0x88e3b4, 0x029a82), (0x716afe, 0x4731c3),
        ]
        let space = CGColorSpaceCreateDeviceRGB()
        let info = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        func color(_ v: Int) -> CGColor {
            CGColor(
                red: CGFloat(v >> 16) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255,
                alpha: 1)
        }
        var result = Data()
        for (i, pair) in colors.enumerated() {
            let c = CGContext(
                data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 768, space: space,
                bitmapInfo: info)!
            c.translateBy(x: 0, y: 192)
            c.scaleBy(x: 3, y: -3)
            c.setLineCap(.round)
            c.setLineJoin(.round)
            let white = 0xffffff
            func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ v: Int) {
                c.setFillColor(color(v))
                c.addPath(
                    CGPath(
                        roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r,
                        transform: nil))
                c.fillPath()
            }
            func ring(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ width: CGFloat, _ v: Int = 0xffffff) {
                c.setStrokeColor(color(v))
                c.setLineWidth(width)
                c.strokeEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
            }
            func line(_ p: [CGFloat], _ width: CGFloat = 3.4, _ v: Int = 0xffffff) {
                c.setStrokeColor(color(v))
                c.setLineWidth(width)
                c.move(to: CGPoint(x: p[0], y: p[1]))
                for j in stride(from: 2, to: p.count, by: 2) { c.addLine(to: CGPoint(x: p[j], y: p[j + 1])) }
                c.strokePath()
            }
            c.addPath(
                CGPath(
                    roundedRect: CGRect(x: 0, y: 0, width: 64, height: 64), cornerWidth: 16, cornerHeight: 16,
                    transform: nil))
            c.clip()
            let gradient = CGGradient(
                colorsSpace: space, colors: [color(pair.0), color(pair.1)] as CFArray, locations: nil)!
            c.drawLinearGradient(
                gradient, start: .zero, end: CGPoint(x: 4, y: 64),
                options: [.drawsAfterEndLocation, .drawsBeforeStartLocation])
            switch i {
            case 0:
                rect(0, 0, 64, 16, 0, 0xff4358)
                for x: CGFloat in [16, 32, 48] { line([x, 6, x, 11], 3) }
            case 1:
                ring(32, 32, 18, 4)
                line([32, 19, 32, 32, 42, 37])
                line([32, 32, 26, 43], 1.6, 0xff8a30)
            case 2:
                line([14, 21, 28, 21])
                line([21, 14, 21, 28])
                line([36, 21, 50, 21])
                line([16, 38, 26, 48])
                line([16, 48, 26, 38])
                line([36, 40, 50, 40], 3.4, 0xffaa44)
                line([36, 46, 50, 46], 3.4, 0xffaa44)
            case 3:
                ring(32, 35, 17, 3.8)
                line([27, 10, 37, 10])
                line([46, 20, 49, 17])
                line([32, 35, 39, 26], 4)
            case 4:
                rect(11, 14, 42, 38, 6, white)
                for j: CGFloat in [24, 32, 40] { line([18, j, 46, j], 2.3, 0xe3aa29) }
            case 5:
                for j: CGFloat in [18, 32, 46] {
                    ring(17, j, 4, 2.4)
                    line([28, j, 49, j])
                }
                rect(15, 16, 4, 4, 2, white)
            case 6:
                line([18, 44, 41, 21], 9)
                line([46, 16, 47, 15], 9)
                line([16, 43, 13, 51, 21, 48], 2.6)
            case 7:
                rect(10, 15, 20, 14, 4, white)
                rect(10, 20, 44, 30, 5, white)
                line([13, 26, 51, 26], 2, 0xa6caff)
            case 8:
                line([15, 21, 26, 32, 15, 43], 4, 0x6aefd4)
                line([31, 43, 48, 43], 4, 0x6aefd4)
            case 9:
                ring(32, 32, 20, 3)
                line([15, 41, 25, 30, 31, 37, 39, 27, 50, 40], 3)
                rect(23, 19, 7, 7, 3.5, white)
            case 10:
                rect(18, 15, 28, 30, 14, white)
                rect(17, 29, 30, 15, 5, white)
                line([14, 44, 50, 44], 5)
                line([29, 51, 35, 51], 4)
            case 11:
                for j in 0..<8 {
                    let a = Double(j) * Double.pi / 4
                    line([32 + cos(a) * 15, 32 + sin(a) * 15, 32 + cos(a) * 19, 32 + sin(a) * 19], 6)
                }
                ring(32, 32, 13, 6)
                ring(32, 32, 5, 2)
            case 12:
                ring(28, 28, 14, 4.5)
                line([39, 39, 50, 50], 5)
            case 13:
                rect(13, 15, 29, 34, 5, 0xffbdc8)
                rect(21, 19, 29, 34, 5, white)
                line([28, 30, 43, 30], 2, 0xec6a72)
                line([28, 37, 38, 37], 2, 0xec6a72)
            case 14:
                for y: CGFloat in [20, 32, 44] {
                    let x: CGFloat = y == 32 ? 41 : 23
                    line([13, y, 51, y], 3)
                    rect(x - 5, y - 5, 10, 10, 5, white)
                }
            default:
                ring(32, 25, 11, 4)
                rect(14, 26, 36, 26, 6, white)
                line([32, 36, 32, 42], 4, 0x4938cd)
            }
            let out = CGContext(
                data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: space,
                bitmapInfo: info)!
            out.interpolationQuality = .high
            out.draw(c.makeImage()!, in: CGRect(x: 0, y: 0, width: 64, height: 64))
            result.append(out.data!.assumingMemoryBound(to: UInt8.self), count: 16384)
        }
        try result.write(to: URL(fileURLWithPath: "Mobile/Design/GuestIcons.rgba"))
    }
}
