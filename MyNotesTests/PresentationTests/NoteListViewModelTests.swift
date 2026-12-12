//
//  NoteListViewModelTests.swift
//  MyNotesTests
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Combine
import Foundation
import SwiftUI
import Testing
@testable import MyNotes

@MainActor
@Suite("NoteListViewModel deletion")
struct NoteListViewModelDeletionTests {
  private let deleteUseCase = DeleteNoteUseCaseMock()
  private let viewModel: NoteListViewModel
  private let note = Note(id: UUID(), date: .now, mood: .normal, title: "Note", message: "")

  init() {
    viewModel = NoteListViewModel(
      model: NoteListModel(fetchAllNotesUseCase: FetchAllNotesUseCaseMock(), deleteNoteUseCase: deleteUseCase),
      navigationPath: NavigationPath()
    )
  }

  @Test func requestingDeletionAsksForConfirmationAndDeletesNothing() {
    viewModel.requestDelete(note: note)

    #expect(viewModel.noteToDelete == note)
    #expect(deleteUseCase.deletedNotes.isEmpty)
  }

  @Test func cancellingKeepsTheNote() {
    viewModel.requestDelete(note: note)
    viewModel.cancelDelete()

    #expect(viewModel.noteToDelete == nil)
    #expect(deleteUseCase.deletedNotes.isEmpty)
  }

  @Test func confirmingDeletesTheNoteAndClosesConfirmation() async {
    viewModel.requestDelete(note: note)
    await viewModel.confirmDelete(note: note)

    #expect(viewModel.noteToDelete == nil)
    #expect(deleteUseCase.deletedNotes == [note])
  }

  @Test func failedDeletionStillClosesConfirmation() async {
    deleteUseCase.error = DeleteNoteUseCaseMock.Failure()
    viewModel.requestDelete(note: note)
    await viewModel.confirmDelete(note: note)

    #expect(viewModel.noteToDelete == nil)
  }
}

private final class FetchAllNotesUseCaseMock: FetchAllNotesUseCase {
  var notesPublisher: AnyPublisher<[Note], Never> { Just([]).eraseToAnyPublisher() }
}

private final class DeleteNoteUseCaseMock: DeleteNoteUseCase {
  struct Failure: Error {}

  var error: Error?
  private(set) var deletedNotes: [Note] = []

  func execute(note: Note) async throws {
    if let error { throw error }
    deletedNotes.append(note)
  }
}
