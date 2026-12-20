// LegacyNameMigration: UserDefaults keys of earlier builds move to the current names.
// Each test uses a throw-away suite; the live domain is never read or written.
import Foundation
import Testing
@testable import DynamicNotchApp

/// A throw-away suite pre-filled with `contents`; call `remove()` when done.
struct ScratchDefaults {
    let name = "LegacyNameMigrationTests.\(UUID().uuidString)"
    let defaults: UserDefaults

    init(_ contents: [String: Any] = [:]) {
        defaults = UserDefaults(suiteName: name)!
        for (key, value) in contents { defaults.set(value, forKey: key) }
    }

    func remove() { UserDefaults().removePersistentDomain(forName: name) }
}

@Suite("Legacy name migration: keys")
struct LegacyNameMigrationKeyTests {

    @Test("fresh install: nothing is written")
    func freshInstall() {
        let scratch = ScratchDefaults()
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        for (old, new) in LegacyNameMigration.renamedKeys {
            #expect(scratch.defaults.object(forKey: old) == nil)
            #expect(scratch.defaults.object(forKey: new) == nil)
        }
    }

    @Test("old key only: the value moves to the new key")
    func oldOnly() {
        let contents: [String: Any] = Dictionary(uniqueKeysWithValues: LegacyNameMigration.renamedKeys.enumerated().map {
            ($0.element.old, "value \($0.offset)")
        })
        let scratch = ScratchDefaults(contents)
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        for (index, pair) in LegacyNameMigration.renamedKeys.enumerated() {
            #expect(scratch.defaults.object(forKey: pair.old) == nil, "\(pair.old)")
            #expect(scratch.defaults.string(forKey: pair.new) == "value \(index)", "\(pair.new)")
        }
    }

    @Test("both keys: the new value wins and the old key is removed")
    func both() {
        var contents: [String: Any] = [:]
        for (old, new) in LegacyNameMigration.renamedKeys {
            contents[old] = "old"
            contents[new] = "new"
        }
        let scratch = ScratchDefaults(contents)
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        for (old, new) in LegacyNameMigration.renamedKeys {
            #expect(scratch.defaults.object(forKey: old) == nil)
            #expect(scratch.defaults.string(forKey: new) == "new")
        }
    }

    @Test("idempotent: a second run changes nothing")
    func idempotent() {
        let scratch = ScratchDefaults(["nookSettings": #"{"separatorSpacing":24,"widgets":["timer"]}"#,
                                       "nookTimerLastDuration": 600])
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        let first = SettingsStore(defaults: scratch.defaults)[.widgetsSettings]
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        #expect(SettingsStore(defaults: scratch.defaults)[.widgetsSettings] == first)
        #expect(first.widgets == [.timer])
        #expect(scratch.defaults.integer(forKey: SettingKey.timerLastDuration) == 600)
        #expect(scratch.defaults.object(forKey: "nookSettings") == nil)
    }

    @Test("non-string values keep their type")
    func types() {
        let snapshot = Data([1, 2, 3])
        let scratch = ScratchDefaults(["nook_timers_snap": snapshot, "nookTimerLastDuration": 90])
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        #expect(scratch.defaults.data(forKey: SettingKey.timersSnapshot) == snapshot)
        #expect(scratch.defaults.object(forKey: SettingKey.timerLastDuration) as? Int == 90)
    }
}
