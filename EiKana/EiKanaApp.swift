import AppKit
import SwiftUI
@main
struct EiKanaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    var body: some Scene {
        @Bindable var delegate = delegate
        MenuBarExtra("EiKana", systemImage: "bird.fill", isInserted: $delegate.showMenu) {
            SettingsLink {
                Text("Edit…")
            }
            .keyboardShortcut("e")
            Divider()
            Button("Quit") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        Settings {
            ContentView()
        }
    }
}
@MainActor @Observable
final class AppDelegate: NSObject, NSApplicationDelegate {
    var showMenu = true
    private let imeManager = IMEManager()
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        Task {
            do { try await Task.sleep(for: .seconds(180)) } catch { return }
            showMenu = false
        }
    }
}
