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
    container = try ModelContainer(
      for: NoteData.self,
      configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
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
}
