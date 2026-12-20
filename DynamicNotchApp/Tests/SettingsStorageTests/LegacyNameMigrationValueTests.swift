// LegacyNameMigration: section identifiers that earlier builds stored inside values ("nook",
// "tray", the "trayPosition" CodingKey) read as the current ones and are written in the new form.
import Foundation
import Testing
@testable import DynamicNotchApp

@Suite("Legacy name migration: values")
struct LegacyNameMigrationValueTests {

    @Test("preferredOpenMode and settingsSelectedPane are rewritten")
    func scalars() {
        for (old, new) in [("nook", "widgets"), ("tray", "files")] {
            let scratch = ScratchDefaults([SettingKey.preferredOpenMode: old, SettingKey.settingsSelectedPane: old])
            defer { scratch.remove() }
            LegacyNameMigration.migrateDefaults(scratch.defaults)
            #expect(scratch.defaults.string(forKey: SettingKey.preferredOpenMode) == new)
            #expect(scratch.defaults.string(forKey: SettingKey.settingsSelectedPane) == new)
        }
        let other = ScratchDefaults([SettingKey.settingsSelectedPane: "fanControl"])
        defer { other.remove() }
        LegacyNameMigration.migrateDefaults(other.defaults)
        #expect(other.defaults.string(forKey: SettingKey.settingsSelectedPane) == "fanControl")
    }

    @Test("the new raw values match the migration table")
    func newRawValues() {
        #expect(DynamicNotchState.NotchMode.widgets.rawValue == LegacyNameMigration.currentValue("nook"))
        #expect(DynamicNotchState.NotchMode.files.rawValue == LegacyNameMigration.currentValue("tray"))
        #expect(AppSettings.PaneIdentifier.widgets.rawValue == "widgets")
        #expect(AppSettings.PaneIdentifier.files.rawValue == "files")
        #expect(LiveActivity.files.rawValue == "files")
        #expect(LiveActivity(rawValue: "files") == .files)
        #expect(CaptureDestination.files.rawValue == "files")
        #expect(NotchDropTarget.files.rawValue == "files")
        #expect(LegacyNameMigration.currentValue("media") == "media")
    }

    @Test("disabledActivities: an old id inside liveActivitiesSettings is rewritten")
    func disabledActivities() throws {
        var settings = LiveActivitiesSettings()
        settings.disabledActivities = ["files", "media"]
        settings.maxDisplayCount = 3
        let current = try #require(settings.storedObject as? String)
        let legacy = current.replacingOccurrences(of: #""files""#, with: #""tray""#)
        #expect(legacy.contains(#""tray""#))

        let scratch = ScratchDefaults([SettingKey.liveActivitiesSettings: legacy])
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        let migrated = SettingsStore(defaults: scratch.defaults)[.liveActivitiesSettings]
        #expect(migrated.disabledActivities == ["files", "media"])
        #expect(migrated.maxDisplayCount == 3)
        #expect(migrated == settings)
        #expect(scratch.defaults.string(forKey: SettingKey.liveActivitiesSettings)?.contains("tray") == false)
    }

    @Test("captureWidgetSettings: destination \"tray\" decodes as .files and is written as \"files\"")
    func captureDestination() throws {
        let legacy = #"{"delaySeconds":3,"destination":"tray","imageFormat":"jpg"}"#
        let decoded = try #require(CaptureWidgetSettings.fromStoredObject(legacy))
        #expect(decoded.destination == .files)
        #expect(decoded.delaySeconds == 3)
        #expect(decoded.imageFormat == .jpg)
        let written = try #require(decoded.storedObject as? String)
        #expect(written.contains(#""destination":"files""#))
        #expect(!written.contains("tray"))
        #expect(CaptureWidgetSettings.fromStoredObject(written) == decoded)
    }

    @Test("filesSettings: the \"trayPosition\" key decodes and is written as \"filesPosition\"")
    func filesPosition() throws {
        let legacy = #"{"copyFiles":false,"showLabels":false,"trayPosition":"leftEdge"}"#
        let decoded = try #require(FilesSettings.fromStoredObject(legacy))
        #expect(decoded.filesPosition == .leftEdge)
        #expect(decoded.copyFiles == false)
        #expect(decoded.showLabels == false)
        let written = try #require(decoded.storedObject as? String)
        #expect(written.contains(#""filesPosition":"leftEdge""#))
        #expect(!written.contains("tray"))
        #expect(FilesSettings.fromStoredObject(written) == decoded)
        // the new key wins over a leftover old one
        let both = #"{"filesPosition":"rightEdge","trayPosition":"leftEdge"}"#
        #expect(FilesSettings.fromStoredObject(both)?.filesPosition == .rightEdge)
    }

    @Test("an old traySettings blob survives key and value migration together")
    func traySettingsBlob() {
        let scratch = ScratchDefaults(["traySettings": #"{"keepFilesAfterQuit":false,"trayPosition":"leftEdge"}"#])
        defer { scratch.remove() }
        LegacyNameMigration.migrateDefaults(scratch.defaults)
        let settings = SettingsStore(defaults: scratch.defaults)[.filesSettings]
        #expect(settings.filesPosition == .leftEdge)
        #expect(settings.keepFilesAfterQuit == false)
    }
}
