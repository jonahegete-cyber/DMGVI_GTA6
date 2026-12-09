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
    @State private var gameFolderURL: URL?
    @State private var status = "Looking for the game files…"
    @State private var isLaunching = false
    @State private var showPicker = false

    private var winePath: String? {
        [
            "/opt/homebrew/bin/wine",
            "/usr/local/bin/wine",
            "/opt/homebrew/bin/wine64",
            "/usr/local/bin/wine64"
        ].first { FileManager.default.isExecutableFile(atPath: $0) }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.12, blue: 0.19),
                    Color(red: 0.02, green: 0.28, blue: 0.34),
                    Color(red: 0.82, green: 0.48, blue: 0.24)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(.white.opacity(0.10))
                .frame(width: 440)
                .blur(radius: 3)
                .offset(x: 340, y: -210)

            VStack(spacing: 22) {
                HStack {
                    Text("MACBRIDGE")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .tracking(5)
                    Spacer()
                    Text("EARLY ACCESS")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.65))
                }

                Spacer()

                VStack(spacing: 12) {
                    Text("YOUR GAMES.")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .tracking(2)
                    Text("A NEW SHORE.")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(Color(red: 1, green: 0.78, blue: 0.49))
                    Text("Your game folder. One launch button.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                VStack(spacing: 12) {
                    Label(
                        gameURL?.lastPathComponent ?? "GAME FILES NOT DETECTED",
                        systemImage: gameURL == nil ? "folder.badge.questionmark" : "checkmark.folder"
                    )
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .frame(maxWidth: 390)
                    .padding(.vertical, 14)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                    Button(action: launchGame) {
                        Text(isLaunching ? "STARTING…" : "LAUNCH")
                            .font(.system(size: 19, weight: .black, design: .rounded))
                            .tracking(4)
                            .frame(width: 260)
                            .padding(.vertical, 17)
                            .background(
                                Color(red: 1, green: 0.72, blue: 0.36),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                            .foregroundStyle(Color.black.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                    .disabled(gameURL == nil || isLaunching)

                    Button("CHOOSE GAME FILE MANUALLY") {
                        showPicker = true
                    }
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .buttonStyle(.plain)
                    .foregroundStyle(.white.opacity(0.75))

                    Text(status)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 620)
                }

                Spacer()

                HStack {
                    Text("EXPERIMENTAL • NOT AFFILIATED WITH GAME PUBLISHERS")
                    Spacer()
                    Text("MACBRIDGE 0.3.0")
                }
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
            }
            .padding(34)
            .foregroundStyle(.white)
        }
        .onAppear(perform: detectGameFolder)
        .fileImporter(
            isPresented: $showPicker,
            allowedContentTypes: [.exe],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let selectedURL = urls.first else {
                    status = "No game file selected."
                    return
                }
                gameURL = selectedURL
                gameFolderURL = selectedURL.deletingLastPathComponent()
                status = "Selected. MacBridge will use this folder as the game's working directory."
            case .failure(let error):
                status = "File selection failed: \(error.localizedDescription)"
            }
        }
    }

    // The expected layout is: GTA 6 main folder/MacBridge.app
    // The app checks the folder containing the app bundle for the game's EXE.
    private func detectGameFolder() {
        let appFolder = Bundle.main.bundleURL.deletingLastPathComponent()
        gameFolderURL = appFolder

        let fileManager = FileManager.default
        let expectedFile = appFolder.appendingPathComponent("game_scarlett_master.exe")

        if fileManager.isReadableFile(atPath: expectedFile.path) {
            gameURL = expectedFile
            status = "Game folder detected. Found game_scarlett_master.exe."
            return
        }

        do {
            let files = try fileManager.contentsOfDirectory(
                at: appFolder,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles]
            )
            let executables = files.filter {
                $0.pathExtension.lowercased() == "exe" &&
                fileManager.isReadableFile(atPath: $0.path)
            }

            if executables.count == 1, let onlyExecutable = executables.first {
                gameURL = onlyExecutable
                status = "Found one EXE in the app's folder: \(onlyExecutable.lastPathComponent)"
            } else if executables.count > 1 {
                gameURL = nil
                status = "Game folder found, but there are multiple EXE files. Choose the correct game launcher."
            } else {
                gameURL = nil
                status = "No game EXE found. Put MacBridge.app directly in the game's main folder."
            }
        } catch {
            gameURL = nil
            status = "Could not read the app folder: \(error.localizedDescription)"
        }
    }

    private func launchGame() {
        guard let gameURL else {
            status = "No game EXE selected or detected."
            return
        }
        guard let winePath else {
            status = "Wine is not installed or was not found. A compatibility layer is required."
            NSWorkspace.shared.open(URL(string: "https://www.winehq.org/")!)
            return
        }

        isLaunching = true
        status = "Starting the selected Windows program through Wine…"

        let hasScopedAccess = gameURL.startAccessingSecurityScopedResource()
        defer {
            if hasScopedAccess {
                gameURL.stopAccessingSecurityScopedResource()
            }
            isLaunching = false
        }

        do {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: winePath)
            process.arguments = [gameURL.path]
            process.currentDirectoryURL = gameFolderURL ?? gameURL.deletingLastPathComponent()
            try process.run()
            status = "Wine started. The game may still fail if its graphics or runtime requirements are unsupported."
        } catch {
            status = "Could not start the program: \(error.localizedDescription)"
        }
    }
}

extension UTType {
    static let exe = UTType(filenameExtension: "exe") ?? .data
}
