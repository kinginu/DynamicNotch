import Foundation
import AppKit
import SwiftUI
import Combine
import Observation
// Lists the Nook widgets in order and lets the
// user move them (WidgetsSettings.widgets).
struct ReorderWidgetsView: View {
    @StoredSetting(.widgetsSettings) private var widgetsSettings

    var body: some View {
        List {
            ForEach(widgetsSettings.widgets) { widget in
                Label(widget.name, systemImage: widget.icon)
            }
            .onMove { from, to in
                widgetsSettings.widgets.move(fromOffsets: from, toOffset: to)
            }
        }
        .frame(minHeight: 120)
    }
}
