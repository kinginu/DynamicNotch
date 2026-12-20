import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

import Foundation

// Settings for Files. The legacy keys (filesPosition / autoHide / autoHideDelay / iconSize)
//   have no use site and are kept for stored-value compatibility; the other options are the ones
//   the Files tab implements. Decoding is tolerant (decodeIfPresent, and the key name earlier
//   builds used for filesPosition), so a value stored by an older build keeps working.
struct FilesSettings: Preferences, Decodable, Encodable, Equatable, Hashable {

    // legacy keys (unused by the UI)
    var filesPosition: FilesPosition = .rightEdge
    var autoHide: Bool = true
    var autoHideDelay: Double = 3.0
    var iconSize: CGFloat = 32.0

    // show file names under the Files icons
    var showLabels: Bool = true

    // true: dropped files are copied into the Files folder (FilesStore.addFilesFromURLs copies);
    //   false: the Files tab keeps a reference to the original file.
    var copyFiles: Bool = true

    // keep the Files tab's files across relaunches (FilesStore.persist/loadPersistedFiles)
    var keepFilesAfterQuit: Bool = true

    // remove a file from the Files tab once it has been dragged out to another app
    var removeAfterDraggingOut: Bool = false

    // show the "Files" live activity beside the notch while the Files tab has files
    var showLiveActivity: Bool = true

    // MARK: - FilesPosition

    enum FilesPosition: String, Codable, Equatable, Hashable {
        case rightEdge = "rightEdge"
        case leftEdge = "leftEdge"
    }

    // MARK: - CodingKeys

    enum CodingKeys: String, CodingKey {
        case filesPosition
        case autoHide, autoHideDelay, iconSize, showLabels
        case copyFiles, keepFilesAfterQuit, removeAfterDraggingOut, showLiveActivity
    }

    init() {}

    // tolerant decoding: missing keys fall back to the defaults
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = FilesSettings()
        let legacy = try? decoder.container(keyedBy: LegacyNameMigration.LegacyFilesSettingsKeys.self)
        filesPosition = (try? c.decodeIfPresent(FilesPosition.self, forKey: .filesPosition))
            ?? (try? legacy?.decodeIfPresent(FilesPosition.self, forKey: .filesPosition)) ?? d.filesPosition
        autoHide = (try? c.decodeIfPresent(Bool.self, forKey: .autoHide)) ?? d.autoHide
        autoHideDelay = (try? c.decodeIfPresent(Double.self, forKey: .autoHideDelay)) ?? d.autoHideDelay
        iconSize = (try? c.decodeIfPresent(CGFloat.self, forKey: .iconSize)) ?? d.iconSize
        showLabels = (try? c.decodeIfPresent(Bool.self, forKey: .showLabels)) ?? d.showLabels
        copyFiles = (try? c.decodeIfPresent(Bool.self, forKey: .copyFiles)) ?? d.copyFiles
        keepFilesAfterQuit = (try? c.decodeIfPresent(Bool.self, forKey: .keepFilesAfterQuit)) ?? d.keepFilesAfterQuit
        removeAfterDraggingOut = (try? c.decodeIfPresent(Bool.self, forKey: .removeAfterDraggingOut)) ?? d.removeAfterDraggingOut
        showLiveActivity = (try? c.decodeIfPresent(Bool.self, forKey: .showLiveActivity)) ?? d.showLiveActivity
    }
}
