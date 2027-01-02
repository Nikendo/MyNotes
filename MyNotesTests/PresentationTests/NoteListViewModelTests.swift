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

@Suite("NoteListViewModel year separators")
struct NoteListViewModelYearSeparatorTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private func note(_ year: Int, _ month: Int, _ day: Int) throws -> Note {
        let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
        return Note(id: UUID(), date: date, mood: .normal, title: "Note", message: "")
    }

    @Test func newestFirstShowsYearOfNotesBelow() throws {
        let newer = try note(2027, 1, 1)
        let older = try note(2026, 12, 31)

        #expect(NoteListViewModel.yearSeparators(for: [newer, older], calendar: calendar) == [older.id: older.date])
    }

    @Test func oldestFirstShowsYearOfNotesBelow() throws {
        let older = try note(2026, 12, 31)
        let newer = try note(2027, 1, 1)

        #expect(NoteListViewModel.yearSeparators(for: [older, newer], calendar: calendar) == [newer.id: newer.date])
    }

    @Test func sameYearHasNoSeparators() throws {
        let notes = [try note(2026, 12, 31), try note(2026, 6, 1), try note(2026, 1, 1)]

        #expect(NoteListViewModel.yearSeparators(for: notes, calendar: calendar).isEmpty)
    }

    @Test func everyYearChangeHasItsOwnSeparator() throws {
        let notes = [try note(2027, 1, 1), try note(2026, 5, 1), try note(2024, 5, 1)]

        #expect(
            NoteListViewModel.yearSeparators(for: notes, calendar: calendar)
                == [notes[1].id: notes[1].date, notes[2].id: notes[2].date]
        )
    }

    @Test func shortListsHaveNoSeparators() throws {
        #expect(NoteListViewModel.yearSeparators(for: [], calendar: calendar).isEmpty)
        #expect(NoteListViewModel.yearSeparators(for: [try note(2026, 1, 1)], calendar: calendar).isEmpty)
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

@Suite("App links")
struct AppLinkTests {
    @Test(arguments: ["en", "ru", "es", "de", "ja"])
    func opensThePageInTheAppLanguage(language: String) {
        #expect(AppLink.support.url(language: language).absoluteString == "https://nikendo.github.io/Season-Notes/\(language)/support.html")
        #expect(AppLink.privacyPolicy.url(language: language).absoluteString == "https://nikendo.github.io/Season-Notes/\(language)/privacy.html")
    }

    @Test func everyAppLanguageHasItsOwnPage() {
        for language in Bundle.main.localizations where language != "Base" {
            #expect(AppLink.privacyPolicy.url(language: language).pathComponents.contains(language))
        }
    }

    @Test(arguments: ["fr", nil])
    func opensTheEnglishPageForOtherLanguages(language: String?) {
        #expect(AppLink.privacyPolicy.url(language: language) == AppLink.privacyPolicy.url(language: "en"))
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
