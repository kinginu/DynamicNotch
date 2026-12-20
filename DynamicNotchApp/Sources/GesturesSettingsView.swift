// Settings ▸ Gestures: a form over GestureControlSettings.
import SwiftUI

struct GesturesSettingsView: View {
    @StoredSetting(.gestureControlSettings) private var settings: GestureControlSettings

    var body: some View {
        SettingsForm {
            Section {
                Toggle("Allow gestures", isOn: $settings.allowGestures)
                Toggle("Control media", isOn: $settings.controlMedia)
                Toggle("Open/close the notch", isOn: $settings.controlOpenState)
                Toggle("Invert media gestures", isOn: $settings.invertMediaGestures)
            }
            Section {
                SettingsChoicePicker("Open after hovering for", selection: $settings.hoverOpenDelayMilliseconds,
                                     choices: GestureControlSettings.hoverOpenDelayChoices) { ms in
                    ms == 0 ? Text("Instant") : Text("\(ms) ms")
                }
                SettingsChoicePicker("Hover area", selection: $settings.hoverTriggerPercent,
                                     choices: GestureControlSettings.hoverTriggerPercentChoices) { pct in
                    pct >= 100 ? Text("Whole notch") : Text("\(pct)% of the notch")
                }
            } footer: {
                Text("Hovering opens the notch only over the chosen centred part of the camera housing, never over the live activities beside it or while a mouse button is held, and only after the pointer stays for the chosen time. Clicking opens it at once.")
                    .settingsFootnote()
            }
        }
    }
}
