import AppKit
import SwiftUI

@main struct RenderIcon {
    @MainActor static func main() throws {
        try GuestIcons.export()
        // The guest samples this atlas at half resolution, independent of SwiftUI.
        var atlas = Data()
        for theme in 0..<3 {
            let w = 201
            let h = 437
            let scene = Wallpaper(theme: theme).frame(width: 402, height: 874).clipped()
            let shot = ImageRenderer(content: scene)
            shot.scale = 0.5
            let context = CGContext(
                data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 4 * w,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
            context.draw(shot.cgImage!, in: CGRect(x: 0, y: 0, width: w, height: h))
            let src = context.data!.assumingMemoryBound(to: UInt8.self)
            for i in 0..<(w * h) { atlas.append(src + i * 4, count: 3) }
        }
        try atlas.write(to: URL(fileURLWithPath: "Mobile/Design/Wallpaper.rgb"))
        let surface = ZStack {
            Wallpaper(theme: 0)
            Path { p in
                p.move(to: CGPoint(x: 318, y: 264))
                p.addLine(to: CGPoint(x: 318, y: 760))
                p.move(to: CGPoint(x: 705, y: 264))
                p.addLine(to: CGPoint(x: 457, y: 512))
                p.addLine(to: CGPoint(x: 705, y: 760))
            }.stroke(.white, style: StrokeStyle(lineWidth: 100, lineCap: .round, lineJoin: .round))
                .shadow(color: .black.opacity(0.18), radius: 20, y: 14)
        }.frame(width: 1024, height: 1024).clipped()
        let renderer = ImageRenderer(content: surface)
        renderer.isOpaque = true
        let rgb = CGContext(
            data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 4096,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        rgb.draw(renderer.cgImage!, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
        let png = NSBitmapImageRep(cgImage: rgb.makeImage()!).representation(using: .png, properties: [:])!
        try png.write(to: URL(fileURLWithPath: "Mobile/iPhone/Assets.xcassets/AppIcon.appiconset/Wave.png"))
    }
}
