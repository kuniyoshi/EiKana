import ServiceManagement
import SwiftUI
struct ContentView: View {
    @AppStorage(ModifierKey.preferenceKey) private var modifierKey: ModifierKey = .control
    @State private var launchAtLogin = false
    @State private var loginError: String?
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        Form {
            Picker("切り替えキー", selection: $modifierKey) {
                Text("Control").tag(ModifierKey.control)
                Text("Command").tag(ModifierKey.command)
            }
            .pickerStyle(.segmented)
            Toggle("ログイン時に起動", isOn: Binding(
                get: { launchAtLogin },
                set: { enabled in updateLaunchAtLogin(enabled) }
            ))
            if let loginError {
                Text(loginError).foregroundStyle(.red)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 180)
        .onChange(of: scenePhase, initial: true) { _, _ in
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
    private func updateLaunchAtLogin(_ enabled: Bool) {
        loginError = nil
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            loginError = error.localizedDescription
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
#Preview {
    ContentView()
}
