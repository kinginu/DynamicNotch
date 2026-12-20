// Settings ▸ Widgets ▸ Drop Area. Wording is our own (2026-10-20); the
//   "pipelines" placeholder section was removed (not implemented).
import SwiftUI

struct DropAreaGeneralSettingsTabView: View {
    @StoredSetting(.dropAreaSettings) private var settings

    var body: some View {
        SettingsForm {
            Section {
                Toggle("Enable drop area", isOn: $settings.enabled)
            } header: {
                Text("Drop Area")
            } footer: {
                Text("Drop files on the notch to keep them in the Files tab or send them with AirDrop.")
                    .settingsFootnote()
            }

            Section {
                LabeledContent("Files tab") {
                    Text("Always on")
                        .foregroundStyle(.secondary)
                }
                Toggle("AirDrop", isOn: $settings.showAirDropTarget)
            } header: {
                Text("Targets")
            } footer: {
                Text("Shows an AirDrop area at the right of the Files tab. Drop files on it from Finder or from the Files tab to send them with AirDrop.")
                    .settingsFootnote()
            }
            .disabled(!settings.enabled)
        }
    }
}
