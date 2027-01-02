//
//  NoteListViewModel.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import SwiftUI
import Combine
import os

@MainActor
final class NoteListViewModel: ObservableObject {
  
    enum NavigationCase: Hashable {
        case note(note: Note)
        case newNote
    }

    /// What the list shows instead of notes when there are none to show.
    enum EmptyState: Equatable {
        /// The user has no notes at all.
        case noNotes
        /// The user has notes, but none matches the search query.
        case noSearchResults(query: String)
    }
  
    private let model: NoteListModel
    private let logger = Logger(subsystem: "com.nikendo.app.MyNotes", category: "NoteList")
  
    @Published var notes: [Note] = []
    @Published var searchableText: String = ""
    @Published var navigationPath: NavigationPath
    @Published private(set) var noteToDelete: Note?
    @Published var isDeleteErrorPresented: Bool = false
    /// `nil` while notes are shown, and before the first list of notes arrives (so nothing flashes on launch).
    @Published private(set) var emptyState: EmptyState?

    private var cancellables: Set<AnyCancellable> = []

    init(model: NoteListModel, navigationPath: NavigationPath) {
        self.model = model
        self.navigationPath = navigationPath
        bindInput()
    }

    func requestDelete(note: Note) {
        noteToDelete = note
    }

    func cancelDelete() {
        noteToDelete = nil
    }

    func confirmDelete(note: Note) async {
        noteToDelete = nil
        do {
            try await model.deleteNoteUseCase(note: note)
        } catch {
            logger.error("Failed to delete the note: \(error.localizedDescription, privacy: .public)")
            isDeleteErrorPresented = true
        }
    }
  
    func navigateToExistedNote(note: Note) {
        navigationPath.append(NavigationCase.note(note: note))
    }
  
    func navigateToNewNote() {
        navigationPath.append(NavigationCase.newNote)
    }
  
    private func bindInput() {
        model.notesPublisher.combineLatest($searchableText)
            .map { allNotes, searchableText in
                let query = searchableText.trimmingCharacters(in: .whitespacesAndNewlines)
                let notes = Self.notes(allNotes, matching: query)
                return (notes, Self.emptyState(allNotes: allNotes, shownNotes: notes, query: query))
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notes, emptyState in
                self?.notes = notes
                self?.emptyState = emptyState
            }
            .store(in: &cancellables)
    }

    /// Notes whose title or text contains the query, ignoring case and diacritics. An empty query matches every note.
    nonisolated static func notes(_ notes: [Note], matching query: String) -> [Note] {
        guard !query.isEmpty else { return notes }
        return notes.filter { $0.title.localizedStandardContains(query) || $0.message.localizedStandardContains(query) }
    }

    nonisolated static func yearSeparators(for notes: [Note], calendar: Calendar = .current) -> [UUID: Date] {
        var separators: [UUID: Date] = [:]
        for (previous, next) in zip(notes, notes.dropFirst())
        where !calendar.isDate(previous.date, equalTo: next.date, toGranularity: .year) {
            separators[next.id] = next.date
        }
        return separators
    }

    nonisolated static func emptyState(allNotes: [Note], shownNotes: [Note], query: String) -> EmptyState? {
        if allNotes.isEmpty { return .noNotes }
        if shownNotes.isEmpty { return .noSearchResults(query: query) }
        return nil
    }
}
