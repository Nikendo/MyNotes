//
//  NotesMigrationPlan.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import SwiftData

/// The schema version the app reads and writes. When adding a version, point this alias at it.
typealias NotesSchemaCurrent = NotesSchemaV1

/// Every schema version the app has shipped, oldest first, and the steps between them.
///
/// Adding a version: create `NotesSchemaV2` with a copy of the models, change the copy,
/// append it to `schemas`, add a `MigrationStage` from V1 to V2 and update `NotesSchemaCurrent`.
/// Never edit or remove a version that has shipped.
enum NotesMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [NotesSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
