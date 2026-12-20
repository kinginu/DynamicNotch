// Settings ▸ Widgets: General / Widgets / Drop Area sub-tabs.
import SwiftUI

struct WidgetsSettingsView: View {
    // tab selection lives in WidgetsSettingsNavigation (Support/Ext-A.swift) so the
    //   notch's "Open Settings" buttons can jump straight to the Widgets tab.
    @State private var navigation = WidgetsSettingsNavigation.shared

    var body: some View {
        // ScrollView wrapper dropped; Widgets tab added — WidgetsSettingsTabView is
        //   otherwise unreachable. The original nested TabView became a segmented control
        //   (SettingsSubTabs): the native Settings scene would hoist a nested TabView into its toolbar.
        SettingsSubTabs(selection: $navigation.tab, tabs: [
            (.general, "General"), (.widgets, "Manage"), (.dropArea, "Drop Area"),
        ]) { tab in
            switch tab {
            case .general: WidgetsGeneralSettingsTabView()
            case .widgets: WidgetsSettingsTabView()
            case .dropArea: DropAreaGeneralSettingsTabView()
            }
        }
    }
}
