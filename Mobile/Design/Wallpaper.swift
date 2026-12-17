import SwiftUI

struct Wallpaper: View {
    let theme: Int
    var body: some View {
        let colors: [UInt32] =
            switch theme {
            case 1: [0x05294b, 0x0f7189, 0x63e9c2, 0x1870a1, 0x062242]
            case 2: [0x231844, 0x803fb8, 0xff93ad, 0x6e3dbb, 0x271455]
            default: [0x0c1f56, 0x5548b9, 0xff987e, 0x5644c5, 0x0a1645]
            }
        let c = colors.map(Color.init(hex:))
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            LinearGradient(colors: c, startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.85), c[2], .clear],
                        center: .center, startRadius: 0, endRadius: w * 0.68)
                )
                .frame(width: w * 1.4, height: w * 1.4).offset(x: -w * 0.1, y: h * 0.1)
            ForEach(0..<4) { i in
                let t = CGFloat(i)
                let y = h * (0.24 + 0.14 * t)
                let wave = Path { p in
                    p.move(to: CGPoint(x: 0, y: y + h * 0.29))
                    p.addCurve(
                        to: CGPoint(x: w, y: y - h * 0.09),
                        control1: CGPoint(x: w * 0.58, y: y + h * (0.15 - 0.09 * t)),
                        control2: CGPoint(x: w * 0.77, y: y + h * (0.29 - 0.04 * t)))
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                }
                wave.fill(
                    LinearGradient(
                        colors: [c[i == 0 ? 2 : 3], c[4].opacity(0.93), c[1]],
                        startPoint: .topTrailing, endPoint: .bottomLeading)
                )
                .overlay(wave.stroke(.white.opacity(0.24), lineWidth: 1.4))
                .shadow(color: c[4].opacity(0.4), radius: 25, y: -7)
            }
        }
        .ignoresSafeArea()
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16) / 255, green: Double(hex >> 8 & 255) / 255,
            blue: Double(hex & 255) / 255)
    }
}
