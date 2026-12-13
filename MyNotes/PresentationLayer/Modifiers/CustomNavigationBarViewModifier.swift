//
//  CustomNavigationBarViewModifier.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 13.10.2024.
//

import SwiftUI

struct ThemedScreenBackgroundModifier: ViewModifier {
  let color: Color

  func body(content: Content) -> some View {
    if #available(iOS 26.0, *) {
      content
        .background(color)
        .ignoresSafeArea(.container)
    } else {
      content.background(color, ignoresSafeAreaEdges: .bottom)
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

  func themedScreenBackground(_ color: Color) -> some View {
    modifier(ThemedScreenBackgroundModifier(color: color))
  }
}
