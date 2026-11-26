import SwiftUI
import AVKit
import UIKit
import PhotosUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var player: AVPlayer?
    @State private var importedVideoURL: URL?
    @State private var showingFileImporter = false
    @State private var status = "یک ویدئو انتخاب کنید. برای تلویزیون از دکمه AirPlay استفاده کنید."

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "tv.and.mediabox")
                    .font(.system(size: 54))
                    .foregroundStyle(.tint)

                Text("LG Connect")
                    .font(.largeTitle.bold())

                Text("نمونه اولیه اتصال و پخش ویدئو")
                    .foregroundStyle(.secondary)

                if let player {
                    VideoPlayer(player: player)
                        .frame(minHeight: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    ContentUnavailableView(
                        "هنوز ویدئویی انتخاب نشده",
                        systemImage: "play.rectangle",
                        description: Text("یک ویدئو از گالری یا Files انتخاب کنید.")
                    )
                    .frame(minHeight: 180)
                }

                VStack(spacing: 12) {
                    PhotosPicker(selection: $selectedPhoto, matching: .videos) {
                        Label("انتخاب ویدئو از گالری", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        showingFileImporter = true
                    } label: {
                        Label("انتخاب ویدئو از Files", systemImage: "folder")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    // این کنترل، انتخاب مسیر AirPlay سیستم را باز می‌کند.
                    // آینه‌سازی کل صفحه باید از Control Center انجام شود.
                    AirPlayRoutePicker()
                        .frame(height: 48)
                }

                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer(minLength: 0)
            }
            .padding()
            .navigationTitle("خانه")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedPhoto) { _, item in
                Task { await loadVideo(from: item) }
            }
            .fileImporter(
                isPresented: $showingFileImporter,
                allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    openSecurityScopedVideo(url)
                case .failure(let error):
                    status = "خطا در انتخاب فایل: \(error.localizedDescription)"
                }
            }
        }
    }

    @MainActor
    private func loadVideo(from item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                let destination = FileManager.default.temporaryDirectory
                    .appendingPathComponent("LGConnect-\(UUID().uuidString).mp4")
                try data.write(to: destination, options: .atomic)
                importedVideoURL = destination
                player = AVPlayer(url: destination)
                player?.play()
                status = "ویدئو از Photos بارگذاری شد. برای ارسال به تلویزیون، مسیر AirPlay را انتخاب کنید."
            } else {
                status = "این ویدئو قابل بارگذاری نبود."
            }
        } catch {
            status = "خطا در بارگذاری ویدئو: \(error.localizedDescription)"
        }
    }

    private func openSecurityScopedVideo(_ url: URL) {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent("LGConnect-\(UUID().uuidString)-\(url.lastPathComponent)")
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: url, to: destination)
            importedVideoURL = destination
            player = AVPlayer(url: destination)
            player?.play()
            status = "فایل از Files بارگذاری شد. برای ارسال به تلویزیون، مسیر AirPlay را انتخاب کنید."
        } catch {
            status = "خطا در خواندن فایل: \(error.localizedDescription)"
        }
    }
}

struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView(frame: .zero)
        picker.prioritizesVideoDevices = true
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

#Preview {
    ContentView()
}
