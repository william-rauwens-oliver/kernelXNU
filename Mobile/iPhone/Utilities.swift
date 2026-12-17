import SwiftUI

struct Preferences: View {
    @EnvironmentObject var model: Workspace
    var body: some View {
        Form {
            Section("Apparence") {
                Picker("Fond d’écran", selection: $model.library.theme) {
                    Text("Aurore").tag(0)
                    Text("Lagon").tag(1)
                    Text("Iris").tag(2)
                }
                Wallpaper(theme: model.library.theme).frame(height: 118).clipShape(
                    RoundedRectangle(cornerRadius: 16))
                Toggle("Mode sombre", isOn: $model.library.dark)
                Toggle("Masquer les bannières", isOn: $model.library.focus)
            }
            Section("Données locales") {
                LabeledContent("Notes", value: String(model.library.notes.count))
                LabeledContent("Contacts", value: String(model.library.contacts.count))
                Button("Effacer les apps récentes") { model.library.recent = [] }
            }
            Section("À propos") {
                LabeledContent("kernelXNU", value: "0.2.0")
                LabeledContent("Hôte", value: "iOS")
                Text(
                    "Cette interface utilise les services d’iOS. Le noyau autonome démarre séparément dans QEMU."
                ).font(.footnote)
            }
        }
    }
}

struct Keypad: View {
    @EnvironmentObject var model: Workspace
    let symbols = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "=", "+", "−", "×", "÷"]
    var body: some View {
        VStack {
            Spacer()
            Text("Calcul entier").font(.headline).foregroundStyle(.secondary)
            Text(model.calc.error ? "Erreur" : String(model.calc.value))
                .font(.system(size: 72, weight: .light, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.55).frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityIdentifier("result")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                ForEach(0..<16, id: \.self) { i in
                    let k = Calculator.at(i)
                    Button {
                        model.calc.key(k)
                    } label: {
                        Text(symbols[k]).font(.title.weight(.medium))
                            .frame(maxWidth: .infinity, minHeight: 68).contentShape(Rectangle())
                            .background(k >= 11 ? Color.orange : Color.secondary.opacity(0.16), in: Circle())
                            .foregroundStyle(k >= 11 ? Color.white : Color.primary)
                    }.accessibilityIdentifier("key-\(k)")
                }
            }
            Spacer()
        }.padding(24)
    }
}

struct TimeTools: View {
    @EnvironmentObject var model: Workspace
    @State private var timer = false
    var body: some View {
        VStack(spacing: 26) {
            Picker("Horloge", selection: $timer) {
                Text("Chronomètre").tag(false)
                Text("Minuteur").tag(true)
            }.pickerStyle(.segmented)
            Spacer()
            TimelineView(.periodic(from: .now, by: 0.1)) { _ in
                let t = Int(timer ? model.timer.remaining : model.watch.elapsed(model.uptime))
                Text(
                    timer
                        ? String(format: "%02d:%02d", (t + 999) / 60000, (t + 999) / 1000 % 60)
                        : String(format: "%02d:%02d.%d", t / 60000, t / 1000 % 60, t / 100 % 10)
                )
                .monospacedDigit().font(.system(size: 72, weight: .light, design: .rounded))
                .minimumScaleFactor(0.5).lineLimit(1)
            }
            if timer {
                HStack(spacing: 20) {
                    ForEach([-60, -10, 10, 60], id: \.self) { s in
                        Button("\(s > 0 ? "+" : "")\(s) s") { model.timer.adjust(s) }
                    }
                }.disabled(model.timer.deadline != nil)
            }
            HStack(spacing: 24) {
                Button("Réinitialiser") {
                    if timer { model.timer.reset() } else { model.watch = Phone() }
                }.buttonStyle(.bordered)
                let running = timer ? model.timer.deadline != nil : model.watch.started != nil
                Button(running ? "Pause" : "Démarrer") {
                    let now = model.uptime
                    if timer {
                        model.timer.toggle(now)
                    } else {
                        model.watch.page = .clock
                        model.watch.tap(110, 500, now: now)
                    }
                }.buttonStyle(.borderedProminent)
            }.controlSize(.large)
            Spacer()
        }.padding()
    }
}

struct Records: View {
    @EnvironmentObject var model: Workspace
    let kind: Tool
    @State private var editing: Entry?
    @State private var query = ""
    var records: Binding<[Entry]> {
        switch kind {
        case .contacts: return $model.library.contacts
        case .tasks: return $model.library.tasks
        default: return $model.library.notes
        }
    }

    var body: some View {
        List {
            Button {
                editing = Entry(title: "")
            } label: {
                Label("Ajouter", systemImage: "plus.circle.fill")
            }.accessibilityIdentifier("new-entry")
            ForEach(
                records.wrappedValue.filter {
                    query.isEmpty || $0.title.localizedStandardContains(query)
                        || $0.detail.localizedStandardContains(query)
                }
            ) { entry in
                HStack {
                    if kind == .tasks {
                        Button {
                            if let i = records.wrappedValue.firstIndex(where: { $0.id == entry.id }) {
                                records.wrappedValue[i].done.toggle()
                            }
                        } label: {
                            Image(systemName: entry.done ? "checkmark.circle.fill" : "circle")
                        }.buttonStyle(.borderless).accessibilityLabel("Terminer")
                    }
                    Button {
                        editing = entry
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.title).font(.headline).strikethrough(entry.done)
                            if !entry.detail.isEmpty {
                                Text(entry.detail).foregroundStyle(.secondary).lineLimit(2)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    if kind == .contacts && !entry.detail.isEmpty {
                        Button {
                            model.dial = entry.detail
                            model.launch(.phone)
                        } label: {
                            Image(systemName: "phone.fill")
                        }
                        .buttonStyle(.borderless).accessibilityLabel("Composer")
                        Button {
                            model.recipient = entry.detail
                            model.launch(.messages)
                        } label: {
                            Image(systemName: "bubble.fill")
                        }
                        .buttonStyle(.borderless).accessibilityLabel("Écrire")
                    }
                }
                .swipeActions {
                    Button("Supprimer", role: .destructive) {
                        records.wrappedValue.removeAll { $0.id == entry.id }
                    }
                }
            }
        }
        .searchable(text: $query)
        .sheet(item: $editing) { item in EntryEditor(kind: kind, entries: records, draft: item) }
    }
}

struct EntryEditor: View {
    let kind: Tool
    @Binding var entries: [Entry]
    @State var draft: Entry
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                TextField(kind == .contacts ? "Nom" : "Titre", text: $draft.title).accessibilityIdentifier(
                    "title")
                if kind == .calendar { DatePicker("Date", selection: $draft.date) }
                if kind == .contacts {
                    TextField("Numéro", text: $draft.detail).keyboardType(.phonePad)
                } else {
                    TextEditor(text: $draft.detail).frame(minHeight: 200).accessibilityLabel("Contenu")
                }
            }.navigationTitle(kind.rawValue)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Enregistrer") {
                            if let i = entries.firstIndex(where: { $0.id == draft.id }) {
                                entries[i] = draft
                            } else {
                                entries.insert(draft, at: 0)
                            }
                            dismiss()
                        }.disabled(draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .accessibilityIdentifier("save-entry")
                    }
                }
        }
    }
}

struct Planner: View {
    @EnvironmentObject var model: Workspace
    @State private var day = Date()
    @State private var editing: Entry?
    var body: some View {
        List {
            DatePicker("Jour", selection: $day, displayedComponents: .date).datePickerStyle(.graphical)
            Button {
                editing = Entry(title: "", date: day)
            } label: {
                Label("Nouvel événement", systemImage: "plus.circle")
            }
            ForEach(
                model.library.events.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.sorted {
                    $0.date < $1.date
                }
            ) { event in
                Button {
                    editing = event
                } label: {
                    HStack {
                        Text(event.date, style: .time).foregroundStyle(.secondary)
                        Text(event.title)
                    }
                }.swipeActions {
                    Button("Supprimer", role: .destructive) {
                        model.library.events.removeAll { $0.id == event.id }
                    }
                }
            }
        }.sheet(item: $editing) { event in
            EntryEditor(kind: .calendar, entries: $model.library.events, draft: event)
        }
    }
}
