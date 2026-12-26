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
      Label {
        Text(A11y.NoteList.themeMenuLabel)
      } icon: {
        Image(topBarSymbol: "line.3.horizontal")
      }
    }
    .floatingTopBarItem(tint: appTheme.primaryContainerColor)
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
      Label {
        Text(A11y.NoteList.sortMenuLabel)
      } icon: {
        Image(topBarSymbol: "arrow.up.arrow.down")
      }
    }
    .floatingTopBarItem(tint: appTheme.primaryContainerColor)
    .tint(.primary)
    .accessibilityIdentifier(A11y.NoteList.sortMenuID)
  }
}

private extension Image {
  init(topBarSymbol name: String) {
    let configuration = UIImage.SymbolConfiguration(textStyle: .body, scale: .medium)
    if #available(iOS 26.0, *), let symbol = UIImage(systemName: name, withConfiguration: configuration) {
      self.init(uiImage: symbol)
    } else {
      self.init(systemName: name)
    }
  }
}

private extension View {
  @ViewBuilder func floatingTopBarItem(tint: Color) -> some View {
    if #available(iOS 26.0, *) {
      self
    } else {
      menuStyle(.button)
        .buttonStyle(FloatingCircleButtonStyle(size: 44, tint: tint, font: .body))
    }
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
