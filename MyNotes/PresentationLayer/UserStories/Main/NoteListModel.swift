//
//  NoteListModel.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import Combine

final class NoteListModel {
    private let fetchAllNotesUseCase: FetchAllNotesUseCase
    private let deleteNoteUseCase: DeleteNoteUseCase

    var notesPublisher: AnyPublisher<[Note], Never> {
        fetchAllNotesUseCase.notesPublisher
    }
  
    init(fetchAllNotesUseCase: FetchAllNotesUseCase, deleteNoteUseCase: DeleteNoteUseCase) {
        self.fetchAllNotesUseCase = fetchAllNotesUseCase
        self.deleteNoteUseCase = deleteNoteUseCase
    }
  
    func deleteNoteUseCase(note: Note) async throws {
        try await deleteNoteUseCase.execute(note: note)
    }
}
