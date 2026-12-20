// LegacyNameMigration — moves what earlier builds stored under the old section names (Nook for
// Widgets, Tray for Files) to the current names: UserDefaults keys, stored values and files on disk.
//
// `runAtLaunch()` is called first thing by the app entry point and by AppDelegate.init, before
// any setting is read. Every step is idempotent.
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
}
