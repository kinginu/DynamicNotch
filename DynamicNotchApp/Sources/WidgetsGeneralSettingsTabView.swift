// Settings ▸ Widgets ▸ General: the
//   widgets in the Widgets tab and the layout options of WidgetsSettings (widget order lives in the Manage tab).
import SwiftUI
struct WidgetsGeneralSettingsTabView: View {
    @StoredSetting(.widgetsSettings) private var widgetsSettings

    var body: some View {
        SettingsForm {
            Section {
                LabeledContent("Widgets") {
                    Text(widgetsSettings.widgets.isEmpty
                         ? String(localized: "None")
                         : widgetsSettings.widgets.map { String(localized: String.LocalizationValue($0.name)) }.joined(separator: ", "))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                Button("Choose Widgets…") {
                    WidgetsSettingsNavigation.shared.tab = .widgets
                }
            } header: {
                Text("Widgets")
            }
            Section {
                Slider(value: $widgetsSettings.separatorSpacing, in: 0...24, step: 2) {
                    Text("Space between widgets")
                }
            } header: {
                Text("Layout")
            } footer: {
                Text("Extra space on each side of the separator between two widgets.")
                    .settingsFootnote()
            }
        }
    }
}
