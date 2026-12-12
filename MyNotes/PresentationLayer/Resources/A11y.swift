//
//  A11y.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Foundation

/// Accessibility labels (localized in `Localizable.xcstrings`) and identifiers (never localized, shared with UI tests).
enum A11y {
  enum Common {
    static let clearTextLabel = LocalizedStringResource(
      "a11y.common.clearText",
      defaultValue: "Clear text",
      comment: "VoiceOver label of the button that clears a text field"
    )
    static let clearTextButtonID = "common.clearTextButton"
  }

  enum NoteList {
    static let addNoteLabel = LocalizedStringResource(
      "a11y.noteList.addNote",
      defaultValue: "New note",
      comment: "VoiceOver label of the button that creates a note"
    )
    static let themeMenuLabel = LocalizedStringResource(
      "a11y.noteList.themeMenu",
      defaultValue: "Theme",
      comment: "VoiceOver label of the menu that selects the app theme"
    )
    static let searchLabel = LocalizedStringResource(
      "a11y.noteList.search",
      defaultValue: "Search",
      comment: "VoiceOver label of the button that shows or hides the search field"
    )
    static let searchFieldLabel = LocalizedStringResource(
      "a11y.noteList.searchField",
      defaultValue: "Search notes",
      comment: "VoiceOver label of the search field"
    )
    static let sortMenuLabel = LocalizedStringResource(
      "a11y.noteList.sortMenu",
      defaultValue: "Sort order",
      comment: "VoiceOver label of the menu that selects the notes order"
    )

    static let addNoteButtonID = "noteList.addNoteButton"
    static let themeMenuID = "noteList.themeMenu"
    static let searchButtonID = "noteList.searchButton"
    static let searchFieldID = "noteList.searchField"
    static let sortMenuID = "noteList.sortMenu"
    static let noteCellID = "noteList.noteCell"
    static let confirmDeleteButtonID = "noteList.confirmDeleteButton"
    static let emptyStateID = "noteList.emptyState"
  }

  enum NoteScreen {
    static let dateLabel = LocalizedStringResource(
      "a11y.noteScreen.date",
      defaultValue: "Date",
      comment: "VoiceOver label of the note date picker"
    )
    static let moodLabel = LocalizedStringResource(
      "a11y.noteScreen.mood",
      defaultValue: "Mood",
      comment: "VoiceOver label of the note mood picker"
    )

    static let closeButtonID = "noteScreen.closeButton"
    static let editOrSaveButtonID = "noteScreen.editOrSaveButton"
    static let datePickerID = "noteScreen.datePicker"
    static let moodPickerID = "noteScreen.moodPicker"
    static let titleFieldID = "noteScreen.titleField"
    static let messageFieldID = "noteScreen.messageField"
  }

  enum Mood {
    static let sad = LocalizedStringResource("a11y.mood.sad", defaultValue: "Sad", comment: "VoiceOver name of the 😔 mood")
    static let normal = LocalizedStringResource("a11y.mood.normal", defaultValue: "Neutral", comment: "VoiceOver name of the 😐 mood")
    static let happy = LocalizedStringResource("a11y.mood.happy", defaultValue: "Happy", comment: "VoiceOver name of the 😃 mood")

    static func label(for mood: MyNotes.Mood) -> LocalizedStringResource {
      switch mood {
      case .sad: sad
      case .normal: normal
      case .happy: happy
      }
    }
  }

  enum StorageError {
    static let retryButtonID = "storageError.retryButton"
  }
}
