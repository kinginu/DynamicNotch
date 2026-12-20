import Foundation
import AppKit
import SwiftUI
import Combine
import Observation
// WidgetsView is the main container for the Notch/widget area.
// NotchView draws TopBarView in the notch-height row and dispatches Files mode itself, and the liquid-glass
//   background is drawn by NotchView. WidgetsView only hosts the widget row
//   (Support/NotchWidgetGrid.swift).
struct WidgetsView: View {
    var body: some View {
        NotchWidgetGrid()
    }
}
