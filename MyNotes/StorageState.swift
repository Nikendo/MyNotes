//
//  StorageState.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import SwiftData
import os

/// Result of opening the persistent store. Opening can fail (e.g. a full disk or a damaged store),
/// so the app shows an error screen with a retry instead of crashing at launch.
enum StorageState {
    case ready(NoteRepository)
    case failed

    private static let logger = Logger(subsystem: "com.nikendo.app.MyNotes", category: "Storage")

    static func load(
        makeContainer: () throws -> ModelContainer = { try NotesStore.makeContainer() }
    ) -> StorageState {
        do {
            let container = try makeContainer()
            return .ready(NoteRepositoryImpl(modelContext: ModelContext(container)))
        } catch {
            logger.error("Failed to open the notes store: \(error.localizedDescription, privacy: .public)")
            return .failed
        }
    }
}
