//
//  NotesStore.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Foundation
import SwiftData

/// The only place that creates a `ModelContainer`, so every store uses the versioned schema and the migration plan.
enum NotesStore {
    enum Location {
        /// The app's store on disk (`default.store` in Application Support, same as before versioning).
        case persistent
        /// For previews and tests.
        case inMemory
        /// A store at a specific file, for migration tests.
        case file(URL)
    }

    static func makeContainer(_ location: Location = .persistent) throws -> ModelContainer {
        let schema = Schema(versionedSchema: NotesSchemaCurrent.self)
        let configuration = switch location {
        case .persistent: ModelConfiguration(schema: schema)
        case .inMemory: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        case let .file(url): ModelConfiguration(schema: schema, url: url)
        }
        return try ModelContainer(for: schema, migrationPlan: NotesMigrationPlan.self, configurations: configuration)
    }
}
