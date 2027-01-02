//
//  NoteRepository.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import Combine

protocol NoteRepository: AnyObject {
    var notesPublisher: AnyPublisher<[Note], Never> { get }

    func save(note: Note) async throws
    func delete(note: Note) async throws
}
