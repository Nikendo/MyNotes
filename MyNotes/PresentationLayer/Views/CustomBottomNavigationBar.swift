//
//  CustomBottomNavigationBar.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 13.10.2024.
//

import SwiftUI

struct NewNoteButton: View {
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Label(A11y.NoteList.addNoteLabel, systemImage: "plus")
    }
    .accessibilityIdentifier(A11y.NoteList.addNoteButtonID)
  }
}
