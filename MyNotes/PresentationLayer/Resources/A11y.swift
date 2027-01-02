//
//  A11y.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Foundation

/// Accessibility labels (localized in `Localizable.xcstrings`) and identifiers (never localized, shared with UI tests).
enum A11y {
    enum NoteList {
        static let addNoteLabel = LocalizedStringResource(
            "a11y.noteList.addNote",
            defaultValue: "New note",
            comment: "VoiceOver label of the button that creates a note"
        )
        static let menuLabel = LocalizedStringResource(
            "a11y.noteList.menu",
            defaultValue: "Menu",
            comment: "VoiceOver label of the menu with app themes, support and the privacy policy"
        )
        static let themeMenuLabel = LocalizedStringResource(
            "a11y.noteList.themeMenu",
            defaultValue: "Theme",
            comment: "VoiceOver label of the menu that selects the app theme"
        )
        static let sortMenuLabel = LocalizedStringResource(
            "a11y.noteList.sortMenu",
            defaultValue: "Sort order",
            comment: "VoiceOver label of the menu that selects the notes order"
        )
        static let clearSearchLabel = LocalizedStringResource(
            "a11y.noteList.clearSearch",
            defaultValue: "Clear text",
            comment: "VoiceOver label of the button that clears the search field"
        )
        static let closeSearchLabel = LocalizedStringResource(
            "a11y.noteList.closeSearch",
            defaultValue: "Close search",
            comment: "VoiceOver label of the button that clears the search and closes the keyboard"
        )

        static let searchFieldID = "noteList.searchField"
        static let clearSearchButtonID = "noteList.clearSearchButton"
        static let closeSearchButtonID = "noteList.closeSearchButton"
        static let addNoteButtonID = "noteList.addNoteButton"
        static let themeMenuID = "noteList.themeMenu"
        static let supportLinkID = "noteList.supportLink"
        static let privacyPolicyLinkID = "noteList.privacyPolicyLink"
        static let sortMenuID = "noteList.sortMenu"
        static let noteCellID = "noteList.noteCell"
        static let yearSeparatorID = "noteList.yearSeparator"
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
        static let confirmDiscardButtonID = "noteScreen.confirmDiscardButton"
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
