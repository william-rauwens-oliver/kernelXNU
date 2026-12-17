import SwiftUI

@main
struct KernelPhone: App {
    var body: some Scene {
        WindowGroup { Shell() }
    }
}

struct PhoneScreen: View {
    @State private var phone = Phone()
    private var now: UInt64 { DispatchTime.now().uptimeNanoseconds / 1_000_000 }

    private func render(at date: Date) -> CGImage {
        var buffer = [UInt32](repeating: 0, count: Canvas.width * Canvas.height)
        let time = now
        buffer.withUnsafeMutableBufferPointer {
            Canvas(pixels: $0.baseAddress!).draw(
                phone, now: time,
                utc: UInt32(date.timeIntervalSince1970), hosted: true)
        }
        let bytes = buffer.withUnsafeBytes { Data($0) }
        let info = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipFirst.rawValue
        return CGImage(
            width: Canvas.width, height: Canvas.height,
            bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: Canvas.width * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: info),
            provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
            shouldInterpolate: false, intent: .defaultIntent)!
    }

    private var screenName: String {
        switch phone.page {
        case .home: return "Accueil \(phone.theme + 1)"
        case .clock: return "Chrono"
        case .calculator: return phone.calc.error ? "Erreur" : "Calcul \(phone.calc.value)"
        case .palette: return "Thèmes"
        case .system: return "Infos"
        case .asleep: return "Veille"
        case .timer: return "Minuteur"
        case .alerts: return "Alertes"
        case .memo: return "Notes"
        }
    }

    var body: some View {
        GeometryReader { area in
            let ticking = phone.page == .clock && phone.started != nil
            TimelineView(.periodic(from: .now, by: ticking ? 0.1 : 1)) { tick in
                Image(decorative: render(at: tick.date), scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: area.size.width, height: area.size.height)
            }
            .onReceive(Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()) { _ in
                if phone.timer.deadline != nil { phone.timer.tick(now) }
            }
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { point in
                let x = Int(point.x * CGFloat(Canvas.width) / area.size.width)
                let y = Int(point.y * CGFloat(Canvas.height) / area.size.height)
                phone.tap(x, y, now: now)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("phone")
        .accessibilityLabel("kernelXNU")
        .accessibilityValue(screenName)

        .statusBarHidden()
    }
}
