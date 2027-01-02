//
//  NotesMigrationPlanTests.swift
//  MyNotesTests
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Foundation
import SwiftData
import Testing
@testable import MyNotes

@MainActor
@Suite("NotesMigrationPlan")
struct NotesMigrationPlanTests {
    private let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory.appending(path: "NotesMigrationPlanTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// Builds released before schema versioning created the store from a plain, unversioned schema.
    /// Such a store must open with the migration plan and keep its notes.
    @Test func storeCreatedBeforeVersioningOpensAndKeepsNotes() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "legacy.store")
        let legacyNote = Note(id: UUID(), date: .now, mood: .happy, title: "Legacy", message: "Written by an old build")

        do {
            let legacySchema = Schema([NoteData.self])
            let legacyContainer = try ModelContainer(
                for: legacySchema,
                configurations: ModelConfiguration(schema: legacySchema, url: url)
            )
            let context = ModelContext(legacyContainer)
            context.insert(NoteData(from: legacyNote))
            try context.save()
        }

        let container = try NotesStore.makeContainer(.file(url))
        let notes = try ModelContext(container).fetch(FetchDescriptor<NoteData>()).map { Note(from: $0) }

        #expect(notes == [legacyNote])
    }

    @Test func reopeningVersionedStoreKeepsNotes() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "versioned.store")

        do {
            let context = ModelContext(try NotesStore.makeContainer(.file(url)))
            context.insert(NoteData(id: UUID(), date: .now, mood: .sad, title: "Saved", message: ""))
            try context.save()
        }

        let notes = try ModelContext(try NotesStore.makeContainer(.file(url))).fetch(FetchDescriptor<NoteData>())
        #expect(notes.map(\.title) == ["Saved"])
    }

    @Test func currentSchemaIsTheLatestVersionInThePlan() throws {
        let last = try #require(NotesMigrationPlan.schemas.last)
        #expect(ObjectIdentifier(last) == ObjectIdentifier(NotesSchemaCurrent.self))
    }

    @Test func schemaVersionsAreStrictlyIncreasing() {
        // A closure, not `\.versionIdentifier`: a key path on `any VersionedSchema.Type` crashes the Swift 6.4 compiler.
        let versions = NotesMigrationPlan.schemas.map { $0.versionIdentifier }
        #expect(zip(versions, versions.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test func everyVersionStepHasAMigrationStage() {
        #expect(NotesMigrationPlan.stages.count == NotesMigrationPlan.schemas.count - 1)
    }
}
