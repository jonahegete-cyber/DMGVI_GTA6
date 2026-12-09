import SwiftUI
import AppKit
import UniformTypeIdentifiers

@main
struct MacBridgeApp: App {
    var body: some Scene {
        WindowGroup {
            LauncherView()
                .frame(minWidth: 900, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}

struct LauncherView: View {
    @State private var gameURL: URL?
    @State private var status = "Ready when you are"
    @State private var isLaunching = false
    @State private var showPicker = false

    private var winePath: String? {
        ["/opt/homebrew/bin/wine", "/usr/local/bin/wine", "/opt/homebrew/bin/wine64", "/usr/local/bin/wine64"]
            .first { FileManager.default.isExecutableFile(atPath: $0) }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.02, green: 0.12, blue: 0.19), Color(red: 0.02, green: 0.28, blue: 0.34), Color(red: 0.82, green: 0.48, blue: 0.24)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(.white.opacity(0.10)).frame(width: 440).blur(radius: 3).offset(x: 340, y: -210)
            VStack(spacing: 22) {
                HStack {
                    Text("MACBRIDGE").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(5)
                    Spacer()
                    Text("EARLY ACCESS").font(.system(size: 10, weight: .semibold, design: .monospaced)).tracking(2).foregroundStyle(.white.opacity(0.65))
                }
                Spacer()
                VStack(spacing: 12) {
                    Text("YOUR GAMES.").font(.system(size: 48, weight: .black, design: .rounded)).tracking(2)
                    Text("A NEW SHORE.").font(.system(size: 48, weight: .black, design: .rounded)).tracking(2).foregroundStyle(Color(red: 1, green: 0.78, blue: 0.49))
                    Text("A community-built Windows compatibility launcher for macOS.")
                        .font(.system(size: 14)).foregroundStyle(.white.opacity(0.78))
                }
                Spacer()
                VStack(spacing: 12) {
                    Button { showPicker = true } label: {
                        Label(gameURL?.lastPathComponent ?? "SELECT WINDOWS GAME (.EXE)", systemImage: "folder")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .frame(maxWidth: 390).padding(.vertical, 14)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain)
                    Button(action: launchGame) {
                        Text(isLaunching ? "STARTING…" : "LAUNCH")
                            .font(.system(size: 19, weight: .black, design: .rounded)).tracking(4)
                            .frame(width: 260).padding(.vertical, 17)
                            .background(Color(red: 1, green: 0.72, blue: 0.36), in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(Color.black.opacity(0.85))
                    }.buttonStyle(.plain).disabled(gameURL == nil || isLaunching)
                    Text(status).font(.system(size: 11, design: .monospaced)).foregroundStyle(.white.opacity(0.72))
                }
                Spacer()
                HStack {
                    Text("EXPERIMENTAL • NOT AFFILIATED WITH GAME PUBLISHERS")
                    Spacer()
                    Text("MACBRIDGE 0.2.0")
                }.font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.55))
            }.padding(34).foregroundStyle(.white)
        }
        .fileImporter(isPresented: $showPicker, allowedContentTypes: [.exe], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                gameURL = urls.first
                status = gameURL == nil ? "No game selected" : "Game selected — compatibility is not guaranteed"
            case .failure(let error):
                status = "File selection failed: \(error.localizedDescription)"
            }
        }
    }

    private func launchGame() {
        guard let gameURL else { status = "Select a Windows .exe first"; return }
        guard let winePath else {
            status = "Wine not found. Install a compatible Wine build first."
            NSWorkspace.shared.open(URL(string: "https://www.winehq.org/")!)
            return
        }
        isLaunching = true
        status = "Starting through Wine…"
        let access = gameURL.startAccessingSecurityScopedResource()
        defer {
            if access { gameURL.stopAccessingSecurityScopedResource() }
            isLaunching = false
        }
        do {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: winePath)
            process.arguments = [gameURL.path]
            try process.run()
            status = "Wine process started. Check its output if the game does not open."
        } catch {
            status = "Could not start Wine: \(error.localizedDescription)"
        }
    }
}

extension UTType {
    static let exe = UTType(filenameExtension: "exe") ?? .data
}
