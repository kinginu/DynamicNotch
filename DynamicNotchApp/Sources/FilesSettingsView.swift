// Settings ▸ Files: the options the Files tab implements (FilesSettings).
import SwiftUI

struct FilesSettingsView: View {
    @StoredSetting(.filesSettings) private var settings
    private var filesStore: FilesStore { FilesStore.shared }

    var body: some View {
        SettingsForm {
            Section {
                Toggle(isOn: $settings.copyFiles) {
                    Text("Keep a copy of dropped files")
                    Text("When off, the Files tab refers to the original file instead.")
                }
                Toggle("Keep files after quitting", isOn: $settings.keepFilesAfterQuit)
                Toggle("Remove files after dragging them out", isOn: $settings.removeAfterDraggingOut)
                Toggle("Show file names", isOn: $settings.showLabels)
            } header: {
                Text("General")
            }

            Section {
                LabeledContent("Items:") {
                    Text("\(filesStore.files.count)")
                        .monospacedDigit()
                }
                HStack {
                    Button("Show in Finder") {
                        if let dir = filesStore.storageDirectory {
                            NSWorkspace.shared.activateFileViewerSelecting([dir])
                        }
                    }
                    Button("Remove All", role: .destructive) {
                        filesStore.removeAll()
                    }
                    .disabled(filesStore.files.isEmpty)
                }
            }
        }
        .onChange(of: settings.showLiveActivity) { _, _ in filesStore.updateLiveActivity() }
        .onChange(of: settings.keepFilesAfterQuit) { _, _ in filesStore.filesDidChange() }
    }
}
