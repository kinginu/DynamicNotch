import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

// Content of the open notch in modes .files and .dragging (NotchView gives it a
//   fixed openWidth × (250 − notch height) frame). Layout (user decision 2026-10-20, ideal demo): one row —
//   - left (flexible): .files → FilesScrollView (or FilesEmptyView when empty);
//                      .dragging → the Files drop target (DropAreaFilesTargetView);
//   - right (FilesLayout.airDropZoneWidth): the AirDrop zone (FilesAirDropZone), in both modes at
//     the same place and size, shown when Settings ▸ Widgets ▸ Drop Area ▸ AirDrop is on.
//   The drop targets' frames (DropAreaCoordPreferenceKey) go to NotchViewModel.targetsCoords.
//   Keyboard shortcuts (FilesStore.setupKeyDownMonitor) are active while this view is on screen.
struct FilesView: View {
    @Environment(\.filesStore) private var environmentFilesStore
    @Environment(\.notchViewModel) private var environmentViewModel
    @Environment(\.dynamicNotchState) private var envDynamicNotchState // per-screen state
    @StoredSetting(.dropAreaSettings) private var dropSettings

    private var filesStore: FilesStore { environmentFilesStore ?? FilesStore.shared }
    private var viewModel: NotchViewModel { environmentViewModel ?? .shared }

    var body: some View {
        let dragging = (envDynamicNotchState ?? .shared).mode == .dragging
        HStack(spacing: FilesLayout.spacing) {
            Group {
                if dragging {
                    DropAreaFilesTargetView(viewModel: viewModel)
                        .transition(.opacity)
                } else if filesStore.files.isEmpty {
                    FilesEmptyView()
                } else {
                    FilesScrollView(filesStore: filesStore, showsAirDropButton: !dropSettings.showAirDropTarget)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if dropSettings.showAirDropTarget {
                FilesAirDropZone(filesStore: filesStore, viewModel: viewModel, routed: dragging)
                    .frame(width: FilesLayout.airDropZoneWidth)
            }
        }
        .padding(FilesLayout.insets)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.snappy(duration: 0.2), value: dragging)
        .onPreferenceChange(DropAreaCoordPreferenceKey.self) { frames in
            if viewModel.targetsCoords != frames { viewModel.targetsCoords = frames }
        }
        .onAppear { filesStore.startKeyboardMonitoring() }
        .onDisappear {
            if !viewModel.targetsCoords.isEmpty { viewModel.targetsCoords = [:] }
            filesStore.stopKeyboardMonitoring()
            if filesStore.editingFile != nil { filesStore.editingFile = nil }
        }
    }
}

/// Shared geometry of the Files tab and of the drop targets (2026-10-20), so the drop
/// layout (.dragging) lines up with the open Files tab (.files).
enum FilesLayout {
    /// width of the AirDrop zone on the right
    static let airDropZoneWidth: CGFloat = 150
    /// gap between the left column and the AirDrop zone
    static let spacing: CGFloat = NotchWidgetMetrics.spacing
    static let insets = EdgeInsets(top: 4, leading: 12, bottom: 12, trailing: 12)
}
