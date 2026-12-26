//
//  NoteListTopBar.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 25.12.2022.
//

import SwiftUI

struct NoteListTopBar: ToolbarContent {
  @Binding var appTheme: AppSettings.AppTheme
  @Binding var notesOrder: AppSettings.NotesOrder

  var body: some ToolbarContent {
    ToolbarItem(placement: .topBarLeading) {
      themeMenu
    }
    ToolbarItem(placement: .topBarTrailing) {
      sortMenu
    }
  }

  private var themeMenu: some View {
    Menu {
      Picker(A11y.NoteList.themeMenuLabel, selection: $appTheme.animation()) {
        ForEach(AppSettings.AppTheme.allCases, id: \.self) { theme in
          Text(theme.name).tag(theme)
        }
      }
      .pickerStyle(.inline)
    } label: {
      Label(A11y.NoteList.themeMenuLabel, systemImage: "line.3.horizontal")
    }
    .tint(.primary)
    .accessibilityIdentifier(A11y.NoteList.themeMenuID)
  }

  private var sortMenu: some View {
    Menu {
      Picker(A11y.NoteList.sortMenuLabel, selection: $notesOrder) {
        Text(L10n.NoteList.sortNewestFirst).tag(AppSettings.NotesOrder.reversed)
        Text(L10n.NoteList.sortOldestFirst).tag(AppSettings.NotesOrder.forwarded)
      }
      .pickerStyle(.inline)
    } label: {
      Label(A11y.NoteList.sortMenuLabel, systemImage: "arrow.up.arrow.down")
    }
    .tint(.primary)
    .accessibilityIdentifier(A11y.NoteList.sortMenuID)
  }
}

extension View {
  func noteListTopBar(
    appTheme: Binding<AppSettings.AppTheme>,
    notesOrder: Binding<AppSettings.NotesOrder>
  ) -> some View {
    toolbar {
      NoteListTopBar(appTheme: appTheme, notesOrder: notesOrder)
    }
  }
}
