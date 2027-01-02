//
//  NotesSchemaV1.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import SwiftData

/// First released schema. It matches the model the app shipped with before versioning was added,
/// so stores created by earlier builds open as V1 without any migration.
enum NotesSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [NoteData.self]
    }
}
