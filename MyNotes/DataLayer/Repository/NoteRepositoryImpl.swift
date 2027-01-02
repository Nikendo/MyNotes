//
//  NoteRepositoryImpl.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import SwiftData
import Foundation
import Combine
import os

final class NoteRepositoryImpl: NoteRepository {
    private let logger = Logger(subsystem: "com.nikendo.app.MyNotes", category: "NoteRepository")
  
    private var modelContext: ModelContext
    private let notesSubject = CurrentValueSubject<[Note], Never>([])

    var notesPublisher: AnyPublisher<[Note], Never> {
        notesSubject.eraseToAnyPublisher()
    }
  
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        do {
            try publishNotes()
        } catch {
            logger.error("Failed to load notes: \(error.localizedDescription, privacy: .public)")
        }
    }
  
    func save(note: Note) async throws {
        var persistentModel: NoteData
    
        // check if the not is existed
        let descriptor = FetchDescriptor<NoteData>()
        if let fromContext = try modelContext.fetch(descriptor).first(where: { $0.id == note.id }) {
            // if the note is existed, update it
            fromContext.title = note.title
            fromContext.message = note.message
            fromContext.date = note.date
            fromContext.mood = note.mood
        } else {
            // else, create new from the domain model
            persistentModel = NoteData(from: note)
            modelContext.insert(persistentModel)
        }
    
        guard modelContext.hasChanges else { return }
        try saveOrResetContext()
        try publishNotes()
    }
  
    func delete(note: Note) async throws {
        let descriptor = FetchDescriptor<NoteData>()
        guard let persistentModel = try modelContext.fetch(descriptor).first(where: { $0.id == note.id }) else {
            logger.warning("Note to delete not found: \(note.id, privacy: .public)")
            return
        }
        modelContext.delete(persistentModel)
    
        guard modelContext.hasChanges else { return }
        try saveOrResetContext()
        try publishNotes()
    }

    private func saveOrResetContext() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext = ModelContext(modelContext.container)
            throw error
        }
    }

    /// Publishes all notes sorted by date, oldest first.
    private func publishNotes() throws {
        let descriptor = FetchDescriptor<NoteData>(sortBy: [SortDescriptor(\.date, order: .forward)])
        let notes = try modelContext.fetch(descriptor).map { Note(from: $0) }
        notesSubject.send(notes)
    }
}
