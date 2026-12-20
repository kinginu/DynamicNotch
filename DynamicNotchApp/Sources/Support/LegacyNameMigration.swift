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

    // MARK: - Launch

    private static let launchOnce: Void = migrateDefaults(.standard)

    /// Migrates the standard defaults once per process.
    static func runAtLaunch() { _ = launchOnce }

    // MARK: - UserDefaults

    /// Renames the keys in `defaults`. Idempotent.
    static func migrateDefaults(_ defaults: UserDefaults) {
        for (old, new) in renamedKeys {
            guard let value = defaults.object(forKey: old) else { continue }
            if defaults.object(forKey: new) == nil {
                defaults.set(value, forKey: new)
                logger.notice("moved setting \(old, privacy: .public) to \(new, privacy: .public)")
            }
            defaults.removeObject(forKey: old)
        }
    }
}
