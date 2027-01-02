//
//  L10n.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import Foundation

/// User-facing strings. Translations live in `Localizable.xcstrings`.
enum L10n {
    enum NoteList {
        static let delete = LocalizedStringResource(
            "noteList.delete",
            defaultValue: "Delete",
            comment: "Swipe action that deletes a note"
        )
        static let deleteConfirmationTitle = LocalizedStringResource(
            "noteList.deleteConfirmation.title",
            defaultValue: "Delete this note?",
            comment: "Title of the dialog that confirms deleting a note"
        )
        static let deleteConfirmationMessage = LocalizedStringResource(
            "noteList.deleteConfirmation.message",
            defaultValue: "The note will be deleted permanently. This can't be undone.",
            comment: "Message of the dialog that confirms deleting a note"
        )
        static let cancel = LocalizedStringResource(
            "noteList.cancel",
            defaultValue: "Cancel",
            comment: "Button that closes the delete confirmation without deleting"
        )
        static let deleteErrorMessage = LocalizedStringResource(
            "noteList.deleteError.message",
            defaultValue: "The note is still in your list. Please try again.",
            comment: "Message of the alert shown when a note could not be deleted"
        )
        static let deleteErrorTitle = LocalizedStringResource(
            "noteList.deleteError.title",
            defaultValue: "Couldn't Delete the Note",
            comment: "Title of the alert shown when a note could not be deleted"
        )
        static let emptyTitle = LocalizedStringResource(
            "noteList.empty.title",
            defaultValue: "No Notes Yet",
            comment: "Title shown on the notes list when the user has no notes"
        )
        static let emptyMessage = LocalizedStringResource(
            "noteList.empty.message",
            defaultValue: "Tap + to write about your day.",
            comment: "Hint shown on the notes list when the user has no notes; + is the new note button"
        )
        static let noSearchResultsTitle = LocalizedStringResource(
            "noteList.noSearchResults.title",
            defaultValue: "No Results",
            comment: "Title shown on the notes list when no note matches the search"
        )
        static func noSearchResultsMessage(_ query: String) -> LocalizedStringResource {
            LocalizedStringResource(
                "noteList.noSearchResults.message",
                defaultValue: "No notes contain “\(query)”. Try a different search.",
                comment: "Shown when no note matches the search. The argument is the text the user searched for"
            )
        }
        static let searchPlaceholder = LocalizedStringResource(
            "noteList.searchPlaceholder",
            defaultValue: "Search",
            comment: "Placeholder of the search field on the notes list"
        )
        static let sortNewestFirst = LocalizedStringResource(
            "noteList.sortNewestFirst",
            defaultValue: "First newest",
            comment: "Sort menu option: newest notes on top"
        )
        static let sortOldestFirst = LocalizedStringResource(
            "noteList.sortOldestFirst",
            defaultValue: "First oldest",
            comment: "Sort menu option: oldest notes on top"
        )
        static let support = LocalizedStringResource(
            "noteList.support",
            defaultValue: "Support",
            comment: "Menu item that opens the support web page"
        )
        static let privacyPolicy = LocalizedStringResource(
            "noteList.privacyPolicy",
            defaultValue: "Privacy Policy",
            comment: "Menu item that opens the privacy policy web page"
        )
    }

    enum Theme {
        static let spring = LocalizedStringResource("theme.spring", defaultValue: "Spring", comment: "App theme name")
        static let summer = LocalizedStringResource("theme.summer", defaultValue: "Summer", comment: "App theme name")
        static let autumn = LocalizedStringResource("theme.autumn", defaultValue: "Autumn", comment: "App theme name")
        static let winter = LocalizedStringResource("theme.winter", defaultValue: "Winter", comment: "App theme name")
    }

    enum NoteScreen {
        static let close = LocalizedStringResource(
            "noteScreen.close",
            defaultValue: "Close",
            comment: "Button that closes the note screen"
        )
        static let discard = LocalizedStringResource(
            "noteScreen.discardConfirmation.discard",
            defaultValue: "Discard Changes",
            comment: "Button that closes the note without saving the changes"
        )
        static let keepEditing = LocalizedStringResource(
            "noteScreen.discardConfirmation.keepEditing",
            defaultValue: "Keep Editing",
            comment: "Button that closes the dialog and returns to editing the note"
        )
        static let discardConfirmationMessage = LocalizedStringResource(
            "noteScreen.discardConfirmation.message",
            defaultValue: "Your changes to this note will be lost.",
            comment: "Message of the dialog shown when closing a note with unsaved changes"
        )
        static let discardConfirmationTitle = LocalizedStringResource(
            "noteScreen.discardConfirmation.title",
            defaultValue: "Close without saving?",
            comment: "Title of the dialog shown when closing a note with unsaved changes"
        )
        static let edit = LocalizedStringResource(
            "noteScreen.edit",
            defaultValue: "Edit",
            comment: "Button that switches the note to edit mode"
        )
        static let save = LocalizedStringResource(
            "noteScreen.save",
            defaultValue: "Save",
            comment: "Button that saves the note"
        )
        static let saveErrorMessage = LocalizedStringResource(
            "noteScreen.saveError.message",
            defaultValue: "Your text is still here. Make sure there is free space on your iPhone and try again.",
            comment: "Message of the alert shown when a note could not be saved"
        )
        static let saveErrorTitle = LocalizedStringResource(
            "noteScreen.saveError.title",
            defaultValue: "Couldn't Save the Note",
            comment: "Title of the alert shown when a note could not be saved"
        )
        static let titlePlaceholder = LocalizedStringResource(
            "noteScreen.titlePlaceholder",
            defaultValue: "Title",
            comment: "Placeholder of the note title field"
        )
        static let messagePlaceholder = LocalizedStringResource(
            "noteScreen.messagePlaceholder",
            defaultValue: "Note text",
            comment: "Placeholder of the note text field"
        )
    }

    enum StorageError {
        static let title = LocalizedStringResource(
            "storageError.title",
            defaultValue: "Unable to open notes",
            comment: "Title of the screen shown when the notes store cannot be opened"
        )
        static let message = LocalizedStringResource(
            "storageError.message",
            defaultValue: "Your notes could not be loaded. Make sure there is free space on your iPhone and try again.",
            comment: "Explanation on the storage error screen"
        )
        static let retry = LocalizedStringResource(
            "storageError.retry",
            defaultValue: "Try Again",
            comment: "Button that retries opening the notes store"
        )
    }
}
