// Settings for the "Files" live activity (Live Activities ▸ Customize).
import SwiftUI

struct FilesLiveActivitySettingsView: View {
    @StoredSetting(.filesSettings) private var settings: FilesSettings

    var body: some View {
        SettingsForm {
            Toggle("Show while Files has items", isOn: $settings.showLiveActivity)
        }
        .onChange(of: settings.showLiveActivity) { _, _ in FilesStore.shared.updateLiveActivity() }
    }
}
