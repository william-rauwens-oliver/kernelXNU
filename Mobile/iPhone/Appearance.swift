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

struct AppIcon: View {
    let tool: Tool
    var size: CGFloat = 62
    var body: some View {
        let (symbol, top, bottom) = tool.design
        let shape = RoundedRectangle(cornerRadius: size * 0.245, style: .continuous)
        ZStack {
            shape.fill(
                LinearGradient(
                    colors: [Color(hex: top), Color(hex: bottom)],
                    startPoint: .top, endPoint: .bottom))
            if tool == .calendar {
                VStack(spacing: -1) {
                    Text(
                        Date.now.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "fr_FR")))
                            .uppercased()
                    )
                    .font(.system(size: size * 0.18, weight: .bold)).foregroundStyle(.red)
                    Text(Date.now, format: .dateTime.day())
                        .font(.system(size: size * 0.49, weight: .medium, design: .rounded)).foregroundStyle(
                            .black)
                }
            } else {
                Image(systemName: symbol).resizable().scaledToFit()
                    .frame(width: size * 0.62, height: size * 0.59)
                    .foregroundStyle(tool == .console ? Color.mint : Color.white)
            }
            shape.strokeBorder(.white.opacity(0.24), lineWidth: 1)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.15), radius: 4, y: 3)
        .accessibilityHidden(true)
    }
}

struct Widget: View {
    @EnvironmentObject var model: Workspace
    let time: Bool
    var body: some View {
        Button {
            model.launch(time ? .clock : .tasks)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                if time {
                    Image(systemName: "clock").font(.title2)
                    Spacer(minLength: 0)
                    Text(model.now, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                        .font(.system(size: 46, weight: .medium, design: .rounded)).monospacedDigit()
                        .minimumScaleFactor(0.55)
                    Text(
                        model.now.formatted(
                            .dateTime.weekday(.wide).day().month(.abbreviated).locale(
                                Locale(identifier: "fr_FR"))
                        ).capitalized
                    )
                    .font(.subheadline.weight(.medium))
                } else {
                    let pending = model.library.tasks.filter { !$0.done }
                    HStack {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.mint)
                        Text("Rappels").font(.headline)
                    }
                    Spacer(minLength: 0)
                    Text("\(pending.count)").font(.system(size: 44, weight: .medium, design: .rounded))
                    Text(pending.first?.title ?? "Ajouter une tâche").font(.subheadline)
                }
            }
            .lineLimit(1).minimumScaleFactor(0.65)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(16).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 27))
            .overlay(RoundedRectangle(cornerRadius: 27).stroke(.white.opacity(0.26)))
            .foregroundStyle(.white).environment(\.colorScheme, .dark)
        }.buttonStyle(.plain)
    }
}
