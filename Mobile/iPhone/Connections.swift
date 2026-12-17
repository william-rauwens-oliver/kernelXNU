import MessageUI
import SafariServices
import SwiftUI

struct Dialer: View {
    @EnvironmentObject var model: Workspace
    @Environment(\.openURL) private var openURL
    @State private var confirm = false
    var number: String { model.dial.filter { "0123456789+".contains($0) } }

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            TextField("Numéro", text: $model.dial).font(.largeTitle).multilineTextAlignment(.center)
                .keyboardType(.phonePad).minimumScaleFactor(0.5)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(Array("123456789+0⌫"), id: \.self) { item in
                    Button {
                        if item == "⌫" {
                            if !model.dial.isEmpty { model.dial.removeLast() }
                        } else if model.dial.count < 24 {
                            model.dial.append(item)
                        }
                    } label: {
                        Text(String(item)).font(.title).frame(width: 68, height: 68)
                            .background(.quaternary, in: Circle())
                    }
                }
            }
            Button {
                confirm = true
            } label: {
                Label("Appeler", systemImage: "phone.fill").padding(.horizontal, 18)
            }.buttonStyle(.borderedProminent).tint(.green).controlSize(.large).disabled(number.isEmpty)
            Spacer()
        }.padding(.horizontal, 38)
            .confirmationDialog("Ouvrir Téléphone ?", isPresented: $confirm, titleVisibility: .visible) {
                Button("Appeler \(number)") {
                    guard let url = URL(string: "tel:\(number)") else { return }
                    openURL(url) { success in
                        if !success { model.issue = "Les appels ne sont pas disponibles sur cet appareil." }
                    }
                }
            }
    }
}

struct Composer: View {
    @EnvironmentObject var model: Workspace
    @State private var show = false
    var body: some View {
        Form {
            TextField("Destinataire", text: $model.recipient).keyboardType(.phonePad)
            Section("Message") { TextEditor(text: $model.draft).frame(minHeight: 160) }
            Button("Ouvrir le composeur iOS") {
                if MFMessageComposeViewController.canSendText() {
                    show = true
                } else {
                    model.issue = "Les SMS sont indisponibles ici. Vous pouvez copier le texte."
                }
            }.disabled(model.draft.isEmpty)
            Button("Copier le texte") { UIPasteboard.general.string = model.draft }.disabled(
                model.draft.isEmpty)
        }
        .sheet(isPresented: $show) {
            MessageSheet(recipient: model.recipient, bodyText: model.draft) { sent in
                show = false
                if sent { model.draft = "" }
            }
        }
    }
}

struct MessageSheet: UIViewControllerRepresentable {
    let recipient: String
    let bodyText: String
    let finish: (Bool) -> Void
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let finish: (Bool) -> Void
        init(_ finish: @escaping (Bool) -> Void) { self.finish = finish }
        func messageComposeViewController(
            _ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult
        ) {
            finish(result == .sent)
        }
    }
    func makeCoordinator() -> Coordinator { Coordinator(finish) }
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        if !recipient.isEmpty { vc.recipients = [recipient] }
        vc.body = bodyText
        vc.messageComposeDelegate = context.coordinator
        return vc
    }
    func updateUIViewController(_ vc: MFMessageComposeViewController, context: Context) {}
}

struct Browser: View {
    @State private var input = ""
    @State private var target: URL?
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "globe").font(.system(size: 72, weight: .light)).foregroundStyle(.blue)
            TextField("Adresse ou recherche", text: $input).textInputAutocapitalization(.never)
                .autocorrectionDisabled().textFieldStyle(.roundedBorder).submitLabel(.go).onSubmit(visit)
            Button("Ouvrir", action: visit).buttonStyle(.borderedProminent)
        }.padding(28)
            .sheet(isPresented: Binding(get: { target != nil }, set: { if !$0 { target = nil } })) {
                if let target { Safari(url: target).ignoresSafeArea() }
            }
    }
    func visit() {
        let s = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return }
        if s.contains("."), !s.contains(" "), let url = URL(string: s.contains("://") ? s : "https://" + s),
            ["https", "http"].contains(url.scheme?.lowercased() ?? ""), url.host != nil
        {
            target = url
        } else {
            var url = URLComponents(string: "https://duckduckgo.com/")
            url?.queryItems = [URLQueryItem(name: "q", value: s)]
            target = url?.url
        }
    }
}

struct Safari: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
