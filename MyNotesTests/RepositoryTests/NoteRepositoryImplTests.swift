//
//  NoteRepositoryImplTests.swift
//  MyNotesTests
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Combine
import Foundation
import SwiftData
import Testing
@testable import MyNotes

@MainActor
@Suite("NoteRepositoryImpl")
struct NoteRepositoryImplTests {
    private let container: ModelContainer
    private let repository: NoteRepositoryImpl

    init() throws {
        container = try NotesStore.makeContainer(.inMemory)
        repository = NoteRepositoryImpl(modelContext: ModelContext(container))
    }

    /// `notesPublisher` is backed by a `CurrentValueSubject`, so the current value arrives synchronously.
    private func publishedNotes() -> [Note] {
        var result: [Note] = []
        let cancellable = repository.notesPublisher.sink { result = $0 }
        cancellable.cancel()
        return result
    }

    private func note(daysAgo: Int, title: String) -> Note {
        Note(
            id: UUID(),
            date: Date.now.addingTimeInterval(-Double(daysAgo) * 86_400),
            mood: .normal,
            title: title,
            message: ""
        )
    }

    @Test func notesArePublishedSortedByDateOldestFirst() async throws {
        try await repository.save(note: note(daysAgo: 1, title: "Yesterday"))
        try await repository.save(note: note(daysAgo: 10, title: "Ten days ago"))
        try await repository.save(note: note(daysAgo: 0, title: "Today"))

        #expect(publishedNotes().map(\.title) == ["Ten days ago", "Yesterday", "Today"])
    }

    @Test func changingNoteDateReordersNotes() async throws {
        let old = note(daysAgo: 5, title: "Old")
        let recent = note(daysAgo: 1, title: "Recent")
        try await repository.save(note: old)
        try await repository.save(note: recent)

        let movedToToday = Note(id: old.id, date: .now, mood: old.mood, title: old.title, message: old.message)
        try await repository.save(note: movedToToday)

        #expect(publishedNotes().map(\.title) == ["Recent", "Old"])
    }

    @Test func savingExistingNoteUpdatesItInsteadOfAddingNew() async throws {
        let original = note(daysAgo: 0, title: "Draft")
        try await repository.save(note: original)

        let edited = Note(id: original.id, date: original.date, mood: .happy, title: "Final", message: "Body")
        try await repository.save(note: edited)

        let notes = publishedNotes()
        #expect(notes == [edited])
    }

    @Test func deletingNoteRemovesItFromPublishedNotes() async throws {
        let kept = note(daysAgo: 1, title: "Kept")
        let removed = note(daysAgo: 0, title: "Removed")
        try await repository.save(note: kept)
        try await repository.save(note: removed)

        try await repository.delete(note: removed)

        #expect(publishedNotes() == [kept])
    }

    @Test(arguments: [true, false])
    func repeatingFailedOperationFailsAgain(isDeletion: Bool) async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "notes.store")
        let existing = note(daysAgo: 1, title: "Existing")
        do {
            let container = try NotesStore.makeContainer(.file(url))
            try await NoteRepositoryImpl(modelContext: ModelContext(container)).save(note: existing)
        }

        let schema = Schema(versionedSchema: NotesSchemaCurrent.self)
        let readOnlyContainer = try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, url: url, allowsSave: false)
        )
        let repository = NoteRepositoryImpl(modelContext: ModelContext(readOnlyContainer))
        let new = note(daysAgo: 0, title: "New")
        for _ in 1...2 {
            await #expect(throws: (any Error).self) {
                if isDeletion {
                    try await repository.delete(note: existing)
                } else {
                    try await repository.save(note: new)
                }
            }
        }
    }
}
