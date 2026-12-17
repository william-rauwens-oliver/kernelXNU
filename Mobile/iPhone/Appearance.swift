import SwiftUI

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
