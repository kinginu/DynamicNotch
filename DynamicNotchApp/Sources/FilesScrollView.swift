import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

// The open Files tab: header (file count, Quick Look / AirDrop / Show in Finder /
//   Clear) above a horizontal strip of tiles (files and stacks, in Files order). Clicking the
//   empty area clears the selection.
//   2026-10-20: FilesView puts this in the left column next to the AirDrop zone, which replaces the
//   header's AirDrop button (`showsAirDropButton` is false while the zone is shown).
struct FilesScrollView: View {
    var filesStore: FilesStore
    var showsAirDropButton: Bool = true

    private var targets: [FilesItem] { filesStore.selectedFiles.isEmpty ? filesStore.files : filesStore.selectedFiles }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // restyle (2026-10-20): secondary caption title + count, round glass
            //   action buttons (WidgetsRoundIconButton), Finder-style tiles below.
            HStack(spacing: 6) {
                Text("Files")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityAddTraits(.isHeader)
                FilesCountView(count: filesStore.files.count)
                    .foregroundStyle(.tertiary)
                Spacer()
                headerButton("eye", help: "Quick Look") {
                    FilesQuickLookSource.shared.show(targets.map(\.url))
                }
                if showsAirDropButton {
                    headerButton("antenna.radiowaves.left.and.right", help: "Send via AirDrop") {
                        filesStore.airDrop(targets)
                    }
                }
                headerButton("folder", help: "Show in Finder") {
                    filesStore.revealInFinder(targets)
                }
                headerButton("trash", help: "Clear Files") {
                    filesStore.removeAll()
                }
            }
            .padding(.horizontal, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 6) {
                    ForEach(filesStore.entries) { item in
                        switch item {
                        case .file(let file):
                            FilesItemView(file: file, filesStore: filesStore)
                        case .stack(let id, let files, let name):
                            FilesStackView(stackID: id, files: files, name: name, filesStore: filesStore)
                        }
                    }
                }
                .padding(.horizontal, 2)
                .padding(.top, 2)
            }
            .background(
                Color.black.opacity(0.001)
                    .onTapGesture { filesStore.selectFile(nil) }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, 2)
    }

    private func headerButton(_ systemImage: String, help: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        WidgetsRoundIconButton(systemImage: systemImage, label: Text(help), diameter: 24, action: action)
    }
}
