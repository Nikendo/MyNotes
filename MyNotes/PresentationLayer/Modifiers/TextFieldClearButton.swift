//
//  TextFieldClearButton.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 10.10.2024.
//

import SwiftUI


struct TextFieldClearButton: ViewModifier {
  @Binding var text: String
  
  func body(content: Content) -> some View {
    content
      .overlay {
        HStack {
          if !text.isEmpty {
            Spacer()
            Button(A11y.Common.clearTextLabel, systemImage: "xmark.circle.fill") {
              text = ""
            }
            .labelStyle(.iconOnly)
            .accessibilityIdentifier(A11y.Common.clearTextButtonID)
          }
        }
      }
  }
}

extension View {
  func showClearButton(_ text: Binding<String>) -> some View {
    self.modifier(TextFieldClearButton(text: text))
  }
}
