// Settings for the "Files" live activity (Live Activities ▸ Customize).
import SwiftUI

struct TrayLiveActivitySettingsView: View {
    @StoredSetting(.traySettings) private var settings: TraySettings

    var body: some View {
        SettingsForm {
            Toggle("Show while Files has items", isOn: $settings.showLiveActivity)
        }
        .onChange(of: settings.showLiveActivity) { _, _ in Tray.shared.updateLiveActivity() }
    }
}
