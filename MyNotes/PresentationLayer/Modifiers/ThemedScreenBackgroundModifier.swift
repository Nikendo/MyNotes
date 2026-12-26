//
//  ThemedScreenBackgroundModifier.swift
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
        .ignoresSafeArea(.container, edges: .top)
    } else {
      content.background(color, ignoresSafeAreaEdges: .bottom)
    }
  }
}

extension View {
  func themedScreenBackground(_ color: Color) -> some View {
    modifier(ThemedScreenBackgroundModifier(color: color))
  }
}
