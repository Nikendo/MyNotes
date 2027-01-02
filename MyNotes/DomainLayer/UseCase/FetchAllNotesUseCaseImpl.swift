//
//  FetchAllNotesUseCaseImpl.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import Combine

final class FetchAllNotesUseCaseImpl: FetchAllNotesUseCase {
    private let repository: NoteRepository
  
    init(repository: NoteRepository) {
        self.repository = repository
    }

    var notesPublisher: AnyPublisher<[Note], Never> {
        repository.notesPublisher
    }
}
