//
//  StorageStateTests.swift
//  MyNotesTests
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import SwiftData
import Testing
@testable import MyNotes

@MainActor
@Suite("StorageState")
struct StorageStateTests {
  private struct StoreUnavailable: Error {}

  @Test func failingStoreProducesFailedStateInsteadOfCrashing() {
    let state = StorageState.load(makeContainer: { throw StoreUnavailable() })

    guard case .failed = state else {
      Issue.record("Expected .failed, got \(state)")
      return
    }
  }

  @Test func workingStoreProducesReadyState() {
    let state = StorageState.load(makeContainer: {
      try ModelContainer(for: NoteData.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    })

    guard case .ready = state else {
      Issue.record("Expected .ready, got \(state)")
      return
    }
  }
}
