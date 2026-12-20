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
            } footer: {
                Text("Hovering opens the notch only over the middle of the camera housing, not its edges or the live activities beside it, and not while a mouse button is held. Clicking opens it at once.")
                    .settingsFootnote()
            }
        }
    }
}
