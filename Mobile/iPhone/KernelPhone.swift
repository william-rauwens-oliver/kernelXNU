import SwiftUI

@main
struct KernelPhone: App {
    var body: some Scene {
        WindowGroup { Shell() }
    }
}

/// Read-only diagnostics for the current host and the app's local workspace.
struct Diagnostics: View {
    @EnvironmentObject var model: Workspace

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    AppIcon(tool: .console, size: 54)
                    VStack(alignment: .leading) {
                        Text("kernelXNU").font(.title2.bold())
                        Text("Environnement iOS").foregroundStyle(.secondary)
                    }
                }
            }
            Section("Appareil") {
                LabeledContent("Système", value: UIDevice.current.systemName + " " + UIDevice.current.systemVersion)
                #if targetEnvironment(simulator)
                LabeledContent("Cible", value: "Simulateur")
                #else
                LabeledContent("Cible", value: UIDevice.current.model)
                #endif
                LabeledContent("Processeurs actifs", value: String(ProcessInfo.processInfo.activeProcessorCount))
                LabeledContent("Mémoire physique", value: ByteCountFormatter.string(
                    fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory))
            }
            Section("Session") {
                LabeledContent("Dernière mise à jour") { Text(model.now, style: .time) }
                LabeledContent("Apps récentes", value: String(model.library.recent.count))
                LabeledContent("Minuteur", value: model.timer.deadline != nil ? "Actif" : "Inactif")
            }
            Section {
                Text("Ces informations concernent l’hôte iOS. Le noyau ARM64 fonctionne séparément dans QEMU.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}
