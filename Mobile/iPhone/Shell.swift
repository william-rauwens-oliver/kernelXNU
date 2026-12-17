import Combine
import SwiftUI

struct Shell: View {
    @StateObject private var model = Workspace()
    @Environment(\.scenePhase) private var phase
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Wallpaper(theme: model.library.theme)
            if model.locked {
                LockScreen().transition(.opacity)
            } else if let app = model.active {
                NavigationStack {
                    content(app)
                        .navigationBarTitleDisplayMode(.inline)
                        .navigationTitle(app.rawValue)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Accueil", systemImage: "house.fill") { model.home() }
                                    .accessibilityIdentifier("home")
                            }
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Récents", systemImage: "rectangle.stack") { model.panel = .recents }
                                    .accessibilityIdentifier("recent")
                            }
                        }
                }
                .id(app)
                .transition(.scale(scale: 0.88).combined(with: .opacity))
            } else {
                Desktop()
            }
            if model.timer.alert && !model.library.focus {
                VStack {
                    Button {
                        model.timer.alert = false
                        if !model.locked { model.launch(.clock) }
                    } label: {
                        Label("Minuteur terminé", systemImage: "timer")
                            .padding().frame(maxWidth: .infinity)
                            .background(.regularMaterial, in: Capsule())
                    }.padding(.horizontal)
                    Spacer()
                }
            }
            Color.black.opacity(model.library.dim).ignoresSafeArea().allowsHitTesting(false)
        }
        .sheet(item: $model.panel) { page in
            PanelView(page: page).presentationDetents([.medium, .large])
        }
        .alert(
            "kernelXNU",
            isPresented: Binding(get: { model.issue != nil }, set: { if !$0 { model.issue = nil } })
        ) {
            Button("OK") { model.issue = nil }
        } message: {
            Text(model.issue ?? "")
        }
        .environmentObject(model)
        .preferredColorScheme(model.library.dark || model.active == nil ? .dark : .light)
        .onReceive(ticker) { _ in model.tick() }
        .onChange(of: phase) { _, value in
            if value == .active { model.tick() }
        }
    }

    @ViewBuilder func content(_ app: Tool) -> some View {
        switch app {
        case .calendar: Planner()
        case .clock: TimeTools()
        case .calculator: Keypad()
        case .settings: Preferences()
        case .notes: Records(kind: .notes)
        case .contacts: Records(kind: .contacts)
        case .tasks: Records(kind: .tasks)
        case .console: Diagnostics()
        case .sketch: Sketch()
        case .phone: Dialer()
        case .messages: Composer()
        case .browser: Browser()
        case .files: LocalFiles()
        case .camera: Gallery(camera: true)
        case .photos: Gallery(camera: false)
        case .music: Music()
        }
    }
}

struct LockScreen: View {
    @EnvironmentObject var model: Workspace
    func unlock() { withAnimation(.snappy) { model.locked = false } }
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "lock.fill").font(.title2).padding(.top, 30)
            Text(
                model.now.formatted(
                    .dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "fr_FR"))
                ).capitalized
            )
            .font(.title3.weight(.medium)).padding(.top, 12)
            Text(model.now, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                .font(.system(size: 94, weight: .semibold, design: .rounded))
                .monospacedDigit().minimumScaleFactor(0.65).lineLimit(1)
            Spacer()
            Button(action: unlock) {
                VStack(spacing: 8) {
                    Image(systemName: "chevron.up")
                    Text("Ouvrir").font(.headline)
                }.frame(width: 160, height: 80)
            }.accessibilityIdentifier("unlock").padding(.bottom, 24)
        }
        .foregroundStyle(.white).shadow(color: .black.opacity(0.14), radius: 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .gesture(DragGesture().onEnded { if $0.translation.height < -45 { unlock() } })
    }
}

struct Desktop: View {
    @EnvironmentObject var model: Workspace
    var body: some View {
        GeometryReader { geo in
            let side = min(66, geo.size.width * 0.16, geo.size.height * 0.083)
            VStack(spacing: 0) {
                HStack(spacing: 18) {
                    Button("Notifications", systemImage: model.timer.alert ? "bell.badge.fill" : "bell.fill") {
                        model.panel = .alerts
                    }
                    Spacer()
                    Button("Verrouiller", systemImage: "lock.fill") { withAnimation(.easeOut(duration: 0.18)) { model.locked = true } }
                        .accessibilityIdentifier("lock")
                    Button("Commandes", systemImage: "switch.2") { model.panel = .controls }
                        .accessibilityIdentifier("controls")
                }.font(.title3).labelStyle(.iconOnly).frame(height: 44).padding(.horizontal, 9)
                HStack(spacing: 14) {
                    Widget(time: true)
                    Widget(time: false)
                }.frame(height: min(174, geo.size.height * 0.213)).padding(.top, 5)
                Spacer(minLength: 8)
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: geo.size.height * 0.024
                ) {
                    ForEach(Array(Tool.allCases.prefix(12))) { app in
                        shortcut(app, side: side, dock: false)
                    }
                }
                Spacer(minLength: 8)
                Button {
                    model.panel = .search
                } label: {
                    Label("Rechercher", systemImage: "magnifyingglass").font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 8).background(.thinMaterial, in: Capsule())
                }.accessibilityIdentifier("search")
                Spacer(minLength: 8)
                HStack(spacing: 0) {
                    ForEach(Array(Tool.allCases.suffix(4))) { app in
                        shortcut(app, side: side, dock: true)
                    }
                }
                .padding(.horizontal, 5).padding(.vertical, 14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 34))
                .overlay(RoundedRectangle(cornerRadius: 34).stroke(.white.opacity(0.27)))
            }
            .padding(.horizontal, 17).padding(.bottom, 6)
            .foregroundStyle(.white)
            .contentShape(Rectangle())
            .simultaneousGesture(
                DragGesture(minimumDistance: 38).onEnded { value in
                    if value.translation.height < -58 { model.panel = .recents }
                    if value.translation.height > 58 { model.panel = .search }
                })
        }
    }

    func shortcut(_ app: Tool, side: CGFloat, dock: Bool) -> some View {
        Button {
            model.launch(app)
        } label: {
            VStack(spacing: 6) {
                AppIcon(tool: app, size: side)
                if !dock {
                    Text(app.rawValue).font(.system(size: 13, weight: .medium))
                        .shadow(color: .black.opacity(0.7), radius: 3, y: 1).lineLimit(1).minimumScaleFactor(
                            0.7)
                }
            }.frame(maxWidth: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(app.rawValue).accessibilityIdentifier("tool-" + app.rawValue)
    }
}

struct PanelView: View {
    @EnvironmentObject var model: Workspace
    let page: Panel
    @State private var query = ""
    var body: some View {
        NavigationStack {
            Group {
                switch page {
                case .search:
                    List {
                        ForEach(
                            Tool.allCases.filter { query.isEmpty || $0.id.localizedStandardContains(query) }
                        ) { row($0) }
                        if !query.isEmpty {
                            ForEach(
                                model.library.notes.filter {
                                    $0.title.localizedStandardContains(query)
                                        || $0.detail.localizedStandardContains(query)
                                }
                            ) { note in
                                Button {
                                    model.launch(.notes)
                                } label: {
                                    Label(note.title, systemImage: "note.text")
                                }
                            }
                        }
                    }.searchable(text: $query, prompt: "Apps et notes").navigationTitle("Recherche")
                case .recents:
                    List {
                        ForEach(model.library.recent.compactMap(Tool.init(rawValue:))) { row($0) }
                            .onDelete { model.library.recent.remove(atOffsets: $0) }
                    }.overlay { if model.library.recent.isEmpty { Text("Aucune app récente") } }
                        .navigationTitle("Récents")
                case .controls:
                    Form {
                        Toggle("Mode sombre", isOn: $model.library.dark)
                        Toggle("Masquer les bannières", isOn: $model.library.focus)
                        Label("Assombrir l’écran", systemImage: "sun.min.fill")
                        Slider(value: $model.library.dim, in: 0...0.6)
                        row(.settings)
                        row(.clock)
                    }.navigationTitle("Commandes")
                case .alerts:
                    List {
                        if model.timer.alert {
                            Button("Minuteur terminé • Effacer") { model.timer.alert = false }
                        }
                        ForEach(model.library.tasks.filter { !$0.done }) { task in
                            Button {
                                model.launch(.tasks)
                            } label: {
                                Label(task.title, systemImage: "circle")
                            }
                        }
                        if !model.timer.alert && !model.library.tasks.contains(where: { !$0.done }) {
                            Text("Aucune notification")
                        }
                    }.navigationTitle("Notifications")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Fermer") { model.panel = nil } }
        }
    }
    func row(_ app: Tool) -> some View {
        Button {
            model.launch(app)
        } label: {
            HStack {
                AppIcon(tool: app, size: 36)
                Text(app.rawValue)
            }
        }
    }
}
