//
//  NoteListViewModel.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import SwiftUI
import Combine

@MainActor
final class NoteListViewModel: ObservableObject {
  
  enum NavigationCase: Hashable {
    case note(note: Note)
    case newNote
  }
  
  private let model: NoteListModel
  
  @Published var notes: [Note] = []
  @Published var searchableText: String = ""
  @Published var navigationPath: NavigationPath
  @Published private(set) var noteToDelete: Note?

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
      print(error.localizedDescription)
    }
  }
  
  func navigateToExistedNote(note: Note) {
    navigationPath.append(NavigationCase.note(note: note))
  }
  
  func navigateToNewNote() {
    navigationPath.append(NavigationCase.newNote)
  }
  
  private func bindInput() {
    model.notesPublisher.combineLatest($searchableText).compactMap { allNotes, searchableText in
      guard !searchableText.isEmpty else { return allNotes }
      return allNotes.filter { !$0.title.lowercased().isEmpty ? $0.title.lowercased().contains(searchableText.lowercased()) : $0.message.lowercased().contains(searchableText.lowercased()) }
    }
    .receive(on: DispatchQueue.main)
    .assign(to: &$notes)
  }
}
