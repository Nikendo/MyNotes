//
//  FetchAllNotesUseCase.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import Combine

protocol FetchAllNotesUseCase: AnyObject {
    var notesPublisher: AnyPublisher<[Note], Never> { get }
}
