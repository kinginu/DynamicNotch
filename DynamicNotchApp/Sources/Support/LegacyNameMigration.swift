// LegacyNameMigration — moves what earlier builds stored under the old section names (Nook for
// Widgets, Tray for Files) to the current names: UserDefaults keys, stored values and files on disk.
//
// `runAtLaunch()` is called first thing by the app entry point and by AppDelegate.init, before
// any setting is read. The disk moves run when FilesStore / WidgetsModelContainer first ask for
// their location. Every step is idempotent; a failed move keeps using the old location.
// This is the one place that still spells the old names; downgrading after it ran is unsupported.
import Foundation
import os

private let logger = Logger(subsystem: "com.example.dynamicnotch.DynamicNotch", category: "migration")

enum LegacyNameMigration {

    // MARK: - Tables

    /// UserDefaults keys: old name → new name.
    static let renamedKeys: [(old: String, new: String)] = [
        ("nookSettings", SettingKey.widgetsSettings),
        ("traySettings", SettingKey.filesSettings),
        ("nookTimerLastDuration", SettingKey.timerLastDuration),
        ("nook_timers_snap", SettingKey.timersSnapshot),
        ("nook_timers_recents", SettingKey.timersRecents),
        ("nook_pomodoro_state", SettingKey.pomodoroState),
    ]

    /// Stored identifiers of the two sections: old → new. Used for `preferredOpenMode`,
    /// `settingsSelectedPane`, `LiveActivity` ids and `CaptureDestination`.
    static let renamedValues: [String: String] = ["nook": "widgets", "tray": "files"]

    /// String-valued keys whose value is a section identifier.
    static let keysHoldingSectionValues = [SettingKey.preferredOpenMode, SettingKey.settingsSelectedPane]

    /// `value` with an old section identifier replaced by the new one.
    static func currentValue(_ value: String) -> String { renamedValues[value] ?? value }

    /// CodingKeys that `FilesSettings` wrote under an old name.
    enum LegacyFilesSettingsKeys: String, CodingKey {
        case filesPosition = "trayPosition"
    }

    // MARK: - Launch

    private static let launchOnce: Void = migrateDefaults(.standard)

    /// Migrates the standard defaults once per process.
    static func runAtLaunch() { _ = launchOnce }

    // MARK: - UserDefaults

    /// Renames the keys and rewrites old values in `defaults`. Idempotent.
    static func migrateDefaults(_ defaults: UserDefaults) {
        for (old, new) in renamedKeys {
            guard let value = defaults.object(forKey: old) else { continue }
            if defaults.object(forKey: new) == nil {
                defaults.set(value, forKey: new)
                logger.notice("moved setting \(old, privacy: .public) to \(new, privacy: .public)")
            }
            defaults.removeObject(forKey: old)
        }
        for key in keysHoldingSectionValues {
            if let value = defaults.string(forKey: key), currentValue(value) != value {
                defaults.set(currentValue(value), forKey: key)
            }
        }
        migrateDisabledActivities(defaults)
    }

    /// `LiveActivitiesSettings.disabledActivities` holds raw ids, so an old id is rewritten here.
    private static func migrateDisabledActivities(_ defaults: UserDefaults) {
        let key = SettingKey.liveActivitiesSettings
        guard let object = defaults.object(forKey: key),
              var settings = LiveActivitiesSettings.fromStoredObject(object) else { return }
        let migrated = Set(settings.disabledActivities.map(currentValue))
        guard migrated != settings.disabledActivities else { return }
        settings.disabledActivities = migrated
        if let stored = settings.storedObject { defaults.set(stored, forKey: key) }
    }

    // MARK: - Files folder

    /// Folder of the Files tab's copies and its state file.
    struct FilesLocation: Equatable {
        let directory: URL
        let stateFile: URL

        init(directory: URL, stateFileName: String) {
            self.directory = directory
            self.stateFile = directory.appendingPathComponent(stateFileName)
        }
    }

    static let filesDirectoryName = "Files"
    static let filesStateFileName = "filesState.json"
    static let legacyFilesDirectoryName = "TrayFiles"
    static let legacyFilesStateFileName = "trayState.json"

    /// Moves `<base>/TrayFiles` to `<base>/Files` when only the old folder exists, renames its state
    /// file and rewrites the paths in it. Returns the location to use (the old one if a step failed).
    static func migrateFilesDirectory(in base: URL, fileManager: FileManager = .default) -> FilesLocation {
        let old = base.appendingPathComponent(legacyFilesDirectoryName, isDirectory: true)
        let new = base.appendingPathComponent(filesDirectoryName, isDirectory: true)
        let oldLocation = FilesLocation(directory: old, stateFileName: legacyFilesStateFileName)
        let newLocation = FilesLocation(directory: new, stateFileName: filesStateFileName)
        if fileManager.fileExists(atPath: new.path) {
            // finishes a move that was interrupted before the state file was rewritten
            do {
                try migrateFilesState(in: new, movedFrom: old, fileManager: fileManager)
            } catch {
                logger.error("could not migrate \(legacyFilesStateFileName, privacy: .public): \(String(describing: error), privacy: .public)")
            }
            return newLocation
        }
        guard fileManager.fileExists(atPath: old.path) else { return newLocation }
        do {
            try fileManager.moveItem(at: old, to: new)
        } catch {
            logger.error("could not move \(old.path, privacy: .public): \(String(describing: error), privacy: .public)")
            return oldLocation
        }
        do {
            try migrateFilesState(in: new, movedFrom: old, fileManager: fileManager)
        } catch {
            logger.error("could not migrate \(legacyFilesStateFileName, privacy: .public): \(String(describing: error), privacy: .public)")
            do {
                try fileManager.moveItem(at: new, to: old)
                return oldLocation
            } catch {
                logger.fault("could not move \(new.path, privacy: .public) back: \(String(describing: error), privacy: .public)")
            }
        }
        logger.notice("moved \(old.path, privacy: .public) to \(new.path, privacy: .public)")
        return newLocation
    }

    /// Writes `filesState.json` from `trayState.json` (paths under `oldDirectory` rewritten to
    /// `directory`), then removes the old file.
    private static func migrateFilesState(in directory: URL, movedFrom oldDirectory: URL,
                                          fileManager: FileManager) throws {
        let legacy = directory.appendingPathComponent(legacyFilesStateFileName)
        let current = directory.appendingPathComponent(filesStateFileName)
        guard fileManager.fileExists(atPath: legacy.path), !fileManager.fileExists(atPath: current.path) else { return }
        var records = try FilesStateRecord.decode(Data(contentsOf: legacy))
        for index in records.indices {
            records[index].url = relocated(records[index].url, from: oldDirectory, to: directory)
        }
        try FilesStateRecord.encode(records).write(to: current, options: .atomic)
        try fileManager.removeItem(at: legacy)
    }

    /// `url` moved from under `oldDirectory` to under `newDirectory`; other URLs unchanged.
    static func relocated(_ url: URL, from oldDirectory: URL, to newDirectory: URL) -> URL {
        let oldPath = oldDirectory.standardizedFileURL.path
        let path = url.standardizedFileURL.path
        guard url.isFileURL, path.hasPrefix(oldPath + "/") else { return url }
        return URL(fileURLWithPath: newDirectory.standardizedFileURL.path + String(path.dropFirst(oldPath.count)))
    }

    // MARK: - Notes store

    static let notesStoreName = "Notes.store"
    static let legacyNotesStoreName = "Nook.store"
    /// SQLite sidecars that belong to a store and move with it.
    static let storeSidecarSuffixes = ["-shm", "-wal"]

    /// Moves `<base>/Nook.store` (and its sidecars) to `<base>/Notes.store` when only the old store
    /// exists. Returns the store URL to use (the old one if anything is in the way or a move failed).
    static func migrateNotesStore(in base: URL, fileManager: FileManager = .default) -> URL {
        let old = base.appendingPathComponent(legacyNotesStoreName)
        let new = base.appendingPathComponent(notesStoreName)
        guard fileManager.fileExists(atPath: old.path), !fileManager.fileExists(atPath: new.path) else { return new }
        let pairs = ([""] + storeSidecarSuffixes).map {
            (URL(fileURLWithPath: old.path + $0), URL(fileURLWithPath: new.path + $0))
        }
        // a stray sidecar under the new name would be applied to the moved database
        if let stray = pairs.first(where: { fileManager.fileExists(atPath: $0.1.path) }) {
            logger.error("\(stray.1.path, privacy: .public) exists without its store; keeping \(old.path, privacy: .public)")
            return old
        }
        var moved: [(URL, URL)] = []
        for (from, to) in pairs where fileManager.fileExists(atPath: from.path) {
            do {
                try fileManager.moveItem(at: from, to: to)
                moved.append((from, to))
            } catch {
                logger.error("could not move \(from.path, privacy: .public): \(String(describing: error), privacy: .public)")
                for (back, done) in moved.reversed() {
                    do {
                        try fileManager.moveItem(at: done, to: back)
                    } catch {
                        logger.fault("could not move \(done.path, privacy: .public) back: \(String(describing: error), privacy: .public)")
                    }
                }
                return old
            }
        }
        logger.notice("moved \(old.path, privacy: .public) to \(new.path, privacy: .public)")
        return new
    }
}
