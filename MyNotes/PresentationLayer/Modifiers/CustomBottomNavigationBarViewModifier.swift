//
//  CustomBottomNavigationBarViewModifier.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 13.10.2024.
//

import SwiftUI

struct SearchableWithPrimaryActionModifier<PrimaryAction: View>: ViewModifier {
  @Binding var text: String
  let prompt: Text
  let primaryActionTint: Color
  let primaryAction: PrimaryAction

  func body(content: Content) -> some View {
    if #available(iOS 26.0, *) {
      content
        .searchable(text: $text, prompt: prompt)
        .toolbar {
          DefaultToolbarItem(kind: .search, placement: .bottomBar)
          ToolbarSpacer(.fixed, placement: .bottomBar)
          ToolbarItem(placement: .bottomBar) {
            primaryAction
              .buttonStyle(.glassProminent)
              .tint(primaryActionTint)
          }
        }
    } else {
      content
        .searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always), prompt: prompt)
        .toolbar {
          ToolbarItemGroup(placement: .bottomBar) {
            Spacer()
            primaryAction
              .buttonStyle(.borderedProminent)
              .tint(primaryActionTint)
          }
        }
    }
  }
}

extension View {
  func searchable(
    text: Binding<String>,
    prompt: Text,
    primaryActionTint: Color,
    @ViewBuilder primaryAction: () -> some View
  ) -> some View {
    modifier(
      SearchableWithPrimaryActionModifier(
        text: text,
        prompt: prompt,
        primaryActionTint: primaryActionTint,
        primaryAction: primaryAction()
      )
    )
  }
}
