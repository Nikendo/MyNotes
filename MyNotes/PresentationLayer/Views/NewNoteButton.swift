//
//  NewNoteButton.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 13.10.2024.
//

import SwiftUI

struct NewNoteButton: View {
    let foregroundColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                Text(A11y.NoteList.addNoteLabel)
            } icon: {
                Image(systemName: "plus")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(foregroundColor)
            }
        }
        .accessibilityIdentifier(A11y.NoteList.addNoteButtonID)
    }
}
