import AVFoundation
import PencilKit
import PhotosUI
import QuickLook
import SwiftUI

struct LocalFiles: View {
    @EnvironmentObject var model: Workspace
    @State private var importing = false
    @State private var preview: URL?
    @State private var files: [URL] = []
    private var directory: URL { model.directory.appendingPathComponent("Imports") }
    func refresh() {
        files =
            ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil))
            ?? [])
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
    var body: some View {
        List {
            Button {
                importing = true
            } label: {
                Label("Importer une copie", systemImage: "square.and.arrow.down")
            }
            ForEach(files, id: \.self) { url in
                Button {
                    preview = url
                } label: {
                    Label(url.lastPathComponent, systemImage: "doc")
                }
                .swipeActions {
                    Button("Supprimer", role: .destructive) {
                        do {
                            try FileManager.default.removeItem(at: url)
                            refresh()
                        } catch { model.issue = error.localizedDescription }
                    }
                }
            }
        }.onAppear(perform: refresh).quickLookPreview($preview)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.data]) { result in
                do {
                    let source = try result.get()
                    let access = source.startAccessingSecurityScopedResource()
                    defer { if access { source.stopAccessingSecurityScopedResource() } }
                    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                    try FileManager.default.copyItem(
                        at: source, to: directory.appendingPathComponent(source.lastPathComponent))
                    refresh()
                } catch { model.issue = error.localizedDescription }
            }
    }
}

struct Music: View {
    @EnvironmentObject var model: Workspace
    @State private var importing = false
    var body: some View {
        VStack(spacing: 30) {
            AppIcon(tool: .music, size: 168)
            Text(model.song.isEmpty ? "Aucun morceau" : model.song).font(.headline)
            if let player = model.audio {
                TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                    ProgressView(
                        value: min(player.currentTime, player.duration), total: max(player.duration, 1))
                }
                HStack(spacing: 42) {
                    Button("Début", systemImage: "backward.end.fill") { player.currentTime = 0 }
                    Button("Lire", systemImage: "play.fill") { player.play() }
                    Button("Pause", systemImage: "pause.fill") { player.pause() }
                }.labelStyle(.iconOnly).font(.title)
            }
            Button("Choisir un fichier audio") { importing = true }.buttonStyle(.bordered)
        }.padding(28)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.audio]) { result in
                do {
                    let url = try result.get()
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    let local = URL.cachesDirectory.appendingPathComponent(UUID().uuidString)
                        .appendingPathExtension(url.pathExtension)
                    try FileManager.default.copyItem(at: url, to: local)
                    defer { if model.audioFile != local { try? FileManager.default.removeItem(at: local) } }
                    let player = try AVAudioPlayer(contentsOf: local)
                    guard player.prepareToPlay() else {
                        model.issue = "Format non pris en charge."
                        return
                    }
                    model.audio?.stop()
                    if let file = model.audioFile { try? FileManager.default.removeItem(at: file) }
                    model.audioFile = local
                    model.audio = player
                    model.song = url.lastPathComponent
                    player.play()
                } catch { model.issue = error.localizedDescription }
            }
    }
}

struct Gallery: View {
    @EnvironmentObject var model: Workspace
    let camera: Bool
    @State private var capture = false
    @State private var selection: PhotosPickerItem?
    @State private var images: [URL] = []
    @State private var preview: URL?
    private var folder: URL { model.directory.appendingPathComponent("Gallery") }

    func reload() {
        images =
            ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    func add(_ image: UIImage) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let url = folder.appendingPathComponent("\(Date.now.timeIntervalSince1970).jpg")
            guard let data = image.jpegData(compressionQuality: 0.9) else {
                throw CocoaError(.fileWriteUnknown)
            }
            try data.write(to: url, options: .atomic)
            reload()
        } catch { model.issue = error.localizedDescription }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if camera {
                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        Button("Prendre une photo") { capture = true }.buttonStyle(.borderedProminent)
                    } else {
                        Text("Caméra indisponible sur cet appareil.").foregroundStyle(.secondary)
                    }
                }
                PhotosPicker(selection: $selection, matching: .images) {
                    Label("Importer une photo", systemImage: "photo.badge.plus")
                }
                if images.isEmpty {
                    ContentUnavailableView(
                        "Galerie locale", systemImage: "photo.on.rectangle",
                        description: Text("Importez une photo pour la retrouver ici."))
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                    ForEach(images, id: \.self) { url in
                        Button {
                            preview = url
                        } label: {
                            Thumbnail(url: url)
                        }
                        .contextMenu {
                            Button("Supprimer la copie", role: .destructive) {
                                do {
                                    try FileManager.default.removeItem(at: url)
                                    reload()
                                } catch { model.issue = error.localizedDescription }
                            }
                        }
                    }
                }
            }.padding()
        }.onAppear(perform: reload)
            .quickLookPreview($preview)
            .onChange(of: selection) { _, value in
                guard let value else { return }
                Task {
                    defer { selection = nil }
                    if let data = try? await value.loadTransferable(type: Data.self),
                        let image = UIImage(data: data)
                    {
                        add(image)
                    } else {
                        model.issue = "Import impossible."
                    }
                }
            }
            .fullScreenCover(isPresented: $capture) {
                CameraPicker { image in
                    capture = false
                    if let image { add(image) }
                }.ignoresSafeArea()
            }
    }
}

struct Thumbnail: View {
    let url: URL
    @State private var image: UIImage?
    var body: some View {
        Color.clear.aspectRatio(1, contentMode: .fit)
            .overlay { if let image { Image(uiImage: image).resizable().scaledToFill() } }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .task {
                image = await UIImage(contentsOfFile: url.path)?.byPreparingThumbnail(
                    ofSize: CGSize(width: 340, height: 340))
            }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    let done: (UIImage?) -> Void
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let done: (UIImage?) -> Void
        init(_ done: @escaping (UIImage?) -> Void) { self.done = done }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { done(nil) }
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            done(info[.originalImage] as? UIImage)
        }
    }
    func makeCoordinator() -> Coordinator { Coordinator(done) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ picker: UIImagePickerController, context: Context) {}
}

struct Sketch: View {
    @EnvironmentObject var model: Workspace
    @State private var canvas = PKCanvasView()
    @State private var ink: Color = .blue
    var body: some View {
        VStack {
            HStack {
                ColorPicker("Encre", selection: $ink)
                Spacer()
                Button("Annuler") { canvas.undoManager?.undo() }
                Button("Gomme") { canvas.tool = PKEraserTool(.vector) }
                Button("Stylo") { canvas.tool = PKInkingTool(.pen, color: UIColor(ink), width: 5) }
            }.padding()
            Drawing(view: canvas)
        }
        .onAppear {
            let url = model.directory.appendingPathComponent("drawing.pkdrawing")
            if let data = try? Data(contentsOf: url), let drawing = try? PKDrawing(data: data) {
                canvas.drawing = drawing
            }
            canvas.drawingPolicy = .anyInput
            canvas.tool = PKInkingTool(.pen, color: UIColor(ink), width: 5)
        }
        .onChange(of: ink) { _, color in canvas.tool = PKInkingTool(.pen, color: UIColor(color), width: 5) }
        .onDisappear {
            do {
                try canvas.drawing.dataRepresentation().write(
                    to: model.directory.appendingPathComponent("drawing.pkdrawing"), options: .atomic)
            } catch { model.issue = error.localizedDescription }
        }
    }
}

struct Drawing: UIViewRepresentable {
    let view: PKCanvasView
    func makeUIView(context: Context) -> PKCanvasView { view }
    func updateUIView(_ view: PKCanvasView, context: Context) {}
}
