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

  @Test func successfulDeletionShowsNoError() async {
    await viewModel.confirmDelete(note: note)

    #expect(!viewModel.isDeleteErrorPresented)
  }

  @Test func failedDeletionStillClosesConfirmation() async {
    deleteUseCase.error = DeleteNoteUseCaseMock.Failure()
    viewModel.requestDelete(note: note)
    await viewModel.confirmDelete(note: note)

    #expect(viewModel.noteToDelete == nil)
    #expect(viewModel.isDeleteErrorPresented)
  }
}

@Suite("NoteListViewModel search")
struct NoteListViewModelSearchTests {
  private let titled = Note(id: UUID(), date: .now, mood: .normal, title: "Поход в горы", message: "Видели орла")
  private let untitled = Note(id: UUID(), date: .now, mood: .happy, title: "", message: "Купить ёлку")

  @Test func emptyQueryMatchesEveryNote() {
    #expect(NoteListViewModel.notes([titled, untitled], matching: "") == [titled, untitled])
  }

  @Test func findsTextOfANoteThatHasATitle() {
    #expect(NoteListViewModel.notes([titled, untitled], matching: "орла") == [titled])
  }

  @Test func findsTitle() {
    #expect(NoteListViewModel.notes([titled, untitled], matching: "горы") == [titled])
  }

  @Test func ignoresCaseAndDiacritics() {
    #expect(NoteListViewModel.notes([titled, untitled], matching: "ПОХОД") == [titled])
    #expect(NoteListViewModel.notes([titled, untitled], matching: "елку") == [untitled])
  }

  @Test func noMatchFindsNothing() {
    #expect(NoteListViewModel.notes([titled, untitled], matching: "море").isEmpty)
  }
}

@MainActor
@Suite("NoteListViewModel empty state")
struct NoteListViewModelEmptyStateTests {
  private let note = Note(id: UUID(), date: .now, mood: .normal, title: "Поход", message: "")

  private func makeViewModel(notes: [Note]) -> NoteListViewModel {
    NoteListViewModel(
      model: NoteListModel(fetchAllNotesUseCase: FetchAllNotesUseCaseMock(notes: notes), deleteNoteUseCase: DeleteNoteUseCaseMock()),
      navigationPath: NavigationPath()
    )
  }

  /// The view model delivers notes on the next main queue turn.
  private func waitForDelivery() async {
    await withCheckedContinuation { continuation in
      DispatchQueue.main.async { continuation.resume() }
    }
  }

  @Test func showsNothingBeforeNotesArrive() {
    #expect(makeViewModel(notes: []).emptyState == nil)
  }

  @Test func noNotesShowsNoNotesState() async {
    let viewModel = makeViewModel(notes: [])
    await waitForDelivery()

    #expect(viewModel.emptyState == .noNotes)
  }

  @Test func notesHideEmptyState() async {
    let viewModel = makeViewModel(notes: [note])
    await waitForDelivery()

    #expect(viewModel.emptyState == nil)
    #expect(viewModel.notes == [note])
  }

  @Test func searchWithoutMatchesShowsTrimmedQuery() async {
    let viewModel = makeViewModel(notes: [note])
    viewModel.searchableText = "  море "
    await waitForDelivery()

    #expect(viewModel.emptyState == .noSearchResults(query: "море"))
    #expect(viewModel.notes.isEmpty)
  }

  @Test func searchWithoutNotesStillShowsNoNotesState() async {
    let viewModel = makeViewModel(notes: [])
    viewModel.searchableText = "море"
    await waitForDelivery()

    #expect(viewModel.emptyState == .noNotes)
  }
}

@MainActor
@Suite("NoteScreenViewModel closing")
struct NoteScreenViewModelClosingTests {
  private let saveUseCase = SaveNoteUseCaseMock()
  private let note = Note(id: UUID(), date: .now, mood: .normal, title: "Note", message: "Text")

  private func makeNewNote() -> NoteScreenViewModel {
    makeViewModel(note: Note(id: UUID(), date: .now, mood: .normal, title: "", message: ""), isPreview: false)
  }

  private func makeViewModel(note: Note, isPreview: Bool) -> NoteScreenViewModel {
    let viewModel = NoteScreenViewModel(
      model: NoteScreenModel(saveNoteUseCase: saveUseCase),
      note: note,
      isPreview: isPreview
    )
    viewModel.bindInput()
    return viewModel
  }

  @Test func emptyNewNoteClosesImmediately() {
    let viewModel = makeNewNote()
    viewModel.cancel()

    #expect(viewModel.destination == .cancel)
    #expect(!viewModel.isDiscardConfirmationPresented)
  }

  @Test func newNoteWithTextAsksForConfirmation() {
    let viewModel = makeNewNote()
    viewModel.message = "Text"
    viewModel.cancel()

    #expect(viewModel.destination == .none)
    #expect(viewModel.isDiscardConfirmationPresented)
  }

  @Test func previewClosesImmediately() {
    let viewModel = makeViewModel(note: note, isPreview: true)
    viewModel.cancel()

    #expect(viewModel.destination == .cancel)
  }

  @Test func editingWithoutChangesClosesImmediately() {
    let viewModel = makeViewModel(note: note, isPreview: true)
    viewModel.switchToEditMode()
    viewModel.cancel()

    #expect(viewModel.destination == .cancel)
  }

  @Test func changedMoodAsksForConfirmation() {
    let viewModel = makeViewModel(note: note, isPreview: true)
    viewModel.switchToEditMode()
    viewModel.mood = .happy
    viewModel.cancel()

    #expect(viewModel.destination == .none)
    #expect(viewModel.isDiscardConfirmationPresented)
  }

  @Test func discardingClosesWithoutSaving() {
    let viewModel = makeNewNote()
    viewModel.title = "Title"
    viewModel.cancel()
    viewModel.discardChanges()

    #expect(viewModel.destination == .cancel)
    #expect(!viewModel.isDiscardConfirmationPresented)
    #expect(saveUseCase.savedNotes.isEmpty)
  }

  @Test func failedSaveStillAsksForConfirmation() async {
    saveUseCase.error = SaveNoteUseCaseMock.Failure()
    let viewModel = makeViewModel(note: note, isPreview: true)
    viewModel.switchToEditMode()
    viewModel.title = "New title"
    await withCheckedContinuation { continuation in
      saveUseCase.onExecute = { continuation.resume() }
      viewModel.save()
    }
    await Task.yield()

    #expect(viewModel.isSaveErrorPresented)
    viewModel.cancel()

    #expect(viewModel.destination == .none)
    #expect(viewModel.isDiscardConfirmationPresented)
  }
}

private final class SaveNoteUseCaseMock: SaveNoteUseCase {
  struct Failure: Error {}

  var error: Error?
  var onExecute: (() -> Void)?
  private(set) var savedNotes: [Note] = []

  func execute(note: Note) async throws {
    onExecute?()
    if let error { throw error }
    savedNotes.append(note)
  }
}

private final class FetchAllNotesUseCaseMock: FetchAllNotesUseCase {
  private let notes: [Note]

  init(notes: [Note] = []) {
    self.notes = notes
  }

  var notesPublisher: AnyPublisher<[Note], Never> { Just(notes).eraseToAnyPublisher() }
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
