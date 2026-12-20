import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

// The Files drop target shown in the open notch while files are dragged over it
//   (mode .dragging). It takes the place of the Files tab's file strip (left); the AirDrop zone
//   (FilesAirDropZone) stays on the right at the same size as in the open Files tab, so the drop layout
//   and the Files tab layout match (FilesView / FilesLayout, 2026-10-20). The drop itself is received by
//   the notch-wide AppKit destination (FileDropView / NotchDropController), which routes it to
//   NotchViewModel.hoveredDropTargetID; FilesView publishes the targets' frames into
//   NotchViewModel.targetsCoords.
struct DropAreaFilesTargetView: View {
    var viewModel: NotchViewModel

    private var hovered: String? { viewModel.hoveredDropTargetID }

    var body: some View {
        DropAreaTargetView(id: NotchDropTarget.files.rawValue,
                           icon: .symbol("folder.fill.badge.plus"),
                           title: "Files",
                           subtitle: "Drop files here",
                           // Files is the default target when the pointer is between targets
                           isHovered: hovered == NotchDropTarget.files.rawValue
                               || (hovered == nil && viewModel.droppingCoords != nil))
    }
}

/// The AirDrop zone on the right of the open Files tab (user decision 2026-10-20,
/// ideal demo: Files-tab files on the left, AirDrop target on the right).
///   - `.files`: dropping files on it — Files-tab files dragged out of the strip, or a Finder drag
///     released directly on it — sends them via AirDrop (AirDropZoneDropView →
///     NotchDropTempFiles.airDrop(pasteboard:)); clicking it sends the selected Files-tab files (all
///     files when nothing is selected).
///   - `.dragging` (`routed`): drawn only; NotchDropController routes the drop through
///     NotchViewModel.hoveredDropTargetID, as for the Files card.
struct FilesAirDropZone: View {
    var filesStore: FilesStore
    var viewModel: NotchViewModel
    /// the notch is in .dragging (drop routed by NotchDropController)
    var routed: Bool

    @State private var directTargeted = false
    @State private var pointerHover = false

    private var isTargeted: Bool {
        routed ? viewModel.hoveredDropTargetID == NotchDropTarget.airDrop.rawValue : directTargeted
    }

    private var clickTargets: [FilesItem] { filesStore.selectedFiles.isEmpty ? filesStore.files : filesStore.selectedFiles }

    var body: some View {
        DropAreaTargetView(id: NotchDropTarget.airDrop.rawValue,
                           icon: .airDrop,
                           title: "AirDrop",
                           subtitle: "Drop to send",
                           isHovered: isTargeted,
                           isPointerHovered: !routed && pointerHover && !clickTargets.isEmpty)
            .overlay {
                if !routed {
                    AirDropZoneDropView(
                        toolTip: String(localized: "Click or drop files to send via AirDrop"),
                        onTargetedChange: { directTargeted = $0 },
                        onHoverChange: { pointerHover = $0 },
                        onClick: {
                            let urls = clickTargets.map(\.url)
                            if !urls.isEmpty { NotchDropTempFiles.airDrop(urls) }
                        })
                }
            }
            .onChange(of: routed) { _, _ in
                directTargeted = false
                pointerHover = false
            }
    }
}
