// LegacyNameMigration: the Files folder (TrayFiles → Files, its state file) and the notes store
// (Nook.store → Notes.store). Everything happens inside a fresh temporary folder.
import Foundation
import Testing
@testable import DynamicNotchApp

private func scratchFolder() throws -> URL {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("LegacyNameMigrationDiskTests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

private func exists(_ url: URL) -> Bool { FileManager.default.fileExists(atPath: url.path) }

private func write(_ text: String, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try Data(text.utf8).write(to: url)
}

private func read(_ url: URL) throws -> String { String(decoding: try Data(contentsOf: url), as: UTF8.self) }

/// Fails the moves `refuses` picks (the "could not move" paths).
private final class RefusingFileManager: FileManager {
    private let refuses: @Sendable (URL) -> Bool

    init(refusing refuses: @escaping @Sendable (URL) -> Bool = { _ in true }) {
        self.refuses = refuses
        super.init()
    }

    override func moveItem(at srcURL: URL, to dstURL: URL) throws {
        if refuses(srcURL) { throw CocoaError(.fileWriteNoPermission) }
        try super.moveItem(at: srcURL, to: dstURL)
    }
}

@Suite("Legacy name migration: Files folder")
struct LegacyNameMigrationFilesTests {

    @Test("fresh install: the new location, nothing created")
    func freshInstall() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        let location = LegacyNameMigration.migrateFilesDirectory(in: base)
        #expect(location.directory.lastPathComponent == "Files")
        #expect(location.stateFile.lastPathComponent == "filesState.json")
        #expect(!exists(location.directory))
    }

    @Test("TrayFiles moves to Files; state paths under it are rewritten, others kept")
    func moveAndRewrite() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        let old = base.appendingPathComponent("TrayFiles", isDirectory: true)
        let copied = old.appendingPathComponent("A1B2/report final.pdf")
        try write("pdf", to: copied)
        let referenced = URL(fileURLWithPath: "/Users/someone/Documents/notes.txt")
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let stack = UUID()
        let records = [
            FilesStateRecord(url: copied, addedAt: date, name: "report final.pdf", stackID: stack),
            FilesStateRecord(url: referenced, addedAt: date, name: "notes.txt", stackID: nil),
        ]
        try FilesStateRecord.encode(records).write(to: old.appendingPathComponent("trayState.json"))

        let location = LegacyNameMigration.migrateFilesDirectory(in: base)
        let new = base.appendingPathComponent("Files", isDirectory: true)
        #expect(location.directory.standardizedFileURL == new.standardizedFileURL)
        #expect(!exists(old))
        #expect(try read(new.appendingPathComponent("A1B2/report final.pdf")) == "pdf")
        #expect(!exists(new.appendingPathComponent("trayState.json")))

        let migrated = try FilesStateRecord.decode(Data(contentsOf: location.stateFile))
        #expect(migrated.count == 2)
        #expect(migrated[0].url.standardizedFileURL.path == new.appendingPathComponent("A1B2/report final.pdf").standardizedFileURL.path)
        #expect(exists(migrated[0].url))
        #expect(migrated[0].addedAt == date && migrated[0].name == "report final.pdf" && migrated[0].stackID == stack)
        #expect(migrated[1] == records[1])

        // idempotent
        #expect(LegacyNameMigration.migrateFilesDirectory(in: base) == location)
        #expect(try FilesStateRecord.decode(Data(contentsOf: location.stateFile)) == migrated)
    }

    @Test("both folders: the new one is used and the old one is left alone")
    func both() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        try write("old", to: base.appendingPathComponent("TrayFiles/x/a.txt"))
        try write("new", to: base.appendingPathComponent("Files/y/b.txt"))
        let location = LegacyNameMigration.migrateFilesDirectory(in: base)
        #expect(location.directory.lastPathComponent == "Files")
        #expect(try read(base.appendingPathComponent("TrayFiles/x/a.txt")) == "old")
        #expect(try read(base.appendingPathComponent("Files/y/b.txt")) == "new")
    }

    @Test("a failed move keeps the old folder and state file")
    func moveFails() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        let old = base.appendingPathComponent("TrayFiles", isDirectory: true)
        try write("[]", to: old.appendingPathComponent("trayState.json"))
        let location = LegacyNameMigration.migrateFilesDirectory(in: base, fileManager: RefusingFileManager())
        #expect(location.directory.standardizedFileURL == old.standardizedFileURL)
        #expect(location.stateFile.lastPathComponent == "trayState.json")
        #expect(exists(location.stateFile))
        #expect(!exists(base.appendingPathComponent("Files")))
    }

    @Test("an unreadable state file moves the folder back")
    func badStateFile() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        let old = base.appendingPathComponent("TrayFiles", isDirectory: true)
        try write("not json", to: old.appendingPathComponent("trayState.json"))
        let location = LegacyNameMigration.migrateFilesDirectory(in: base)
        #expect(location.directory.standardizedFileURL == old.standardizedFileURL)
        #expect(try read(old.appendingPathComponent("trayState.json")) == "not json")
        #expect(!exists(base.appendingPathComponent("Files")))
    }

    @Test("relocated() only rewrites file URLs under the old folder")
    func relocated() {
        let old = URL(fileURLWithPath: "/c/TrayFiles")
        let new = URL(fileURLWithPath: "/c/Files")
        #expect(LegacyNameMigration.relocated(URL(fileURLWithPath: "/c/TrayFiles/u/a.pdf"), from: old, to: new).path == "/c/Files/u/a.pdf")
        #expect(LegacyNameMigration.relocated(URL(fileURLWithPath: "/c/TrayFilesX/a.pdf"), from: old, to: new).path == "/c/TrayFilesX/a.pdf")
        #expect(LegacyNameMigration.relocated(URL(fileURLWithPath: "/d/a.pdf"), from: old, to: new).path == "/d/a.pdf")
    }
}

@Suite("Legacy name migration: notes store")
struct LegacyNameMigrationStoreTests {

    @Test("fresh install: Notes.store")
    func freshInstall() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        #expect(LegacyNameMigration.migrateNotesStore(in: base).lastPathComponent == "Notes.store")
    }

    @Test("Nook.store and its sidecars move together")
    func moveWithSidecars() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        for suffix in ["", "-shm", "-wal"] { try write("db\(suffix)", to: base.appendingPathComponent("Nook.store\(suffix)")) }
        let url = LegacyNameMigration.migrateNotesStore(in: base)
        #expect(url.lastPathComponent == "Notes.store")
        for suffix in ["", "-shm", "-wal"] {
            #expect(!exists(base.appendingPathComponent("Nook.store\(suffix)")))
            #expect(try read(base.appendingPathComponent("Notes.store\(suffix)")) == "db\(suffix)")
        }
        #expect(LegacyNameMigration.migrateNotesStore(in: base) == url) // idempotent
    }

    @Test("both stores: Notes.store is used, Nook.store left alone")
    func both() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        try write("old", to: base.appendingPathComponent("Nook.store"))
        try write("new", to: base.appendingPathComponent("Notes.store"))
        #expect(LegacyNameMigration.migrateNotesStore(in: base).lastPathComponent == "Notes.store")
        #expect(try read(base.appendingPathComponent("Nook.store")) == "old")
    }

    @Test("a stray sidecar under the new name keeps the old store")
    func straySidecar() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        try write("old", to: base.appendingPathComponent("Nook.store"))
        try write("stray", to: base.appendingPathComponent("Notes.store-wal"))
        #expect(LegacyNameMigration.migrateNotesStore(in: base).lastPathComponent == "Nook.store")
        #expect(try read(base.appendingPathComponent("Nook.store")) == "old")
    }

    @Test("a failed sidecar move rolls back and keeps the old store")
    func sidecarMoveFails() throws {
        let base = try scratchFolder()
        defer { try? FileManager.default.removeItem(at: base) }
        for suffix in ["", "-shm", "-wal"] { try write("db\(suffix)", to: base.appendingPathComponent("Nook.store\(suffix)")) }
        let fileManager = RefusingFileManager { $0.lastPathComponent == "Nook.store-wal" }
        #expect(LegacyNameMigration.migrateNotesStore(in: base, fileManager: fileManager).lastPathComponent == "Nook.store")
        for suffix in ["", "-shm", "-wal"] {
            #expect(try read(base.appendingPathComponent("Nook.store\(suffix)")) == "db\(suffix)")
            #expect(!exists(base.appendingPathComponent("Notes.store\(suffix)")))
        }
    }
}
