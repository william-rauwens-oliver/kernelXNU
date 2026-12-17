import AVFoundation
import SwiftUI

enum Tool: String, CaseIterable, Identifiable {
    case calendar = "Calendrier"
    case clock = "Horloge"
    case photos = "Photos"
    case camera = "Appareil"
    case notes = "Notes"
    case tasks = "Rappels"
    case calculator = "Calcul"
    case files = "Fichiers"
    case contacts = "Contacts"
    case sketch = "Croquis"
    case console = "Console"
    case settings = "Réglages"
    case phone = "Téléphone"
    case browser = "Web"
    case messages = "Messages"
    case music = "Musique"

    var id: String { rawValue }
    var design: (String, UInt32, UInt32) {
        switch self {
        case .calendar: return ("calendar", 0xffffff, 0xeeeeff)
        case .clock: return ("clock.fill", 0x364058, 0x0b0f1c)
        case .photos: return ("photo.on.rectangle.angled", 0xfab86b, 0xf34b84)
        case .camera: return ("camera.fill", 0xa0abc4, 0x434d67)
        case .notes: return ("note.text", 0xffd75a, 0xf49619)
        case .tasks: return ("checklist", 0x83aaff, 0x6352dd)
        case .calculator: return ("plus.forwardslash.minus", 0x55647c, 0x161b29)
        case .files: return ("folder.fill", 0x7ddcff, 0x136fed)
        case .contacts: return ("person.crop.circle.fill", 0x6adac4, 0x009796)
        case .sketch: return ("paintbrush.pointed.fill", 0xff89bd, 0x993fd2)
        case .console: return ("terminal.fill", 0x344e62, 0x101622)
        case .settings: return ("gearshape.fill", 0xbec5ce, 0x566077)
        case .phone: return ("phone.fill", 0x70ed94, 0x04ac5f)
        case .browser: return ("globe", 0x57e3fc, 0x1465fb)
        case .messages: return ("bubble.left.fill", 0x72ecad, 0x00ac83)
        case .music: return ("music.note", 0xff7992, 0xee224e)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16) / 255, green: Double(hex >> 8 & 255) / 255,
            blue: Double(hex & 255) / 255)
    }
}

struct Entry: Identifiable, Codable {
    var id = UUID()
    var title: String
    var detail = ""
    var date = Date()
    var done = false
}

struct Library: Codable {
    var notes: [Entry] = []
    var tasks: [Entry] = []
    var events: [Entry] = []
    var contacts: [Entry] = []
    var theme = 0
    var dark = false
    var focus = false
    var dim = 0.0
    var recent: [Tool.RawValue] = []
}

enum Panel: String, Identifiable {
    case search, recents, controls, alerts
    var id: String { rawValue }
}

@MainActor
final class Workspace: ObservableObject {
    @Published var library = Library() {
        didSet {
            guard writable else { return }
            do { try JSONEncoder().encode(library).write(to: file, options: .atomic) } catch {
                issue = "Impossible d’enregistrer les changements."
            }
        }
    }
    @Published var active: Tool?
    @Published var panel: Panel?
    @Published var locked = true
    @Published var issue: String?
    @Published var timer = Countdown()
    @Published var watch = Phone()
    @Published var calc = Calculator()
    @Published var dial = ""
    @Published var draft = ""
    @Published var recipient = ""
    @Published var audio: AVAudioPlayer?
    @Published var song = ""
    var audioFile: URL?
    @Published var now = Date()
    let directory: URL
    private var file: URL { directory.appendingPathComponent("library.json") }
    private var writable = true
    var uptime: UInt64 { DispatchTime.now().uptimeNanoseconds / 1_000_000 }

    init() {
        let testing = ProcessInfo.processInfo.arguments.contains("--ui-testing")
        directory = URL.applicationSupportDirectory.appendingPathComponent(
            testing ? "TestWorkspace" : "Workspace")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: file.path) {
                library = try JSONDecoder().decode(Library.self, from: Data(contentsOf: file))
            }
        } catch {
            writable = false
            issue = "Lecture impossible. Les données existantes sont conservées en l’état."
        }
    }

    func launch(_ tool: Tool) {
        panel = nil
        var recent = library.recent.filter { $0 != tool.id }
        recent.insert(tool.id, at: 0)
        library.recent = recent
        withAnimation(.snappy) { active = tool }
    }

    func home() {
        panel = nil
        withAnimation(.snappy) { active = nil }
    }

    func tick() {
        now = Date()
        if timer.deadline != nil { timer.tick(uptime) }
    }
}
