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
            content
                .background(color)
                .ignoresSafeArea(.container, edges: .top)
                .overlay(alignment: .top) {
                    Color.clear
                        .frame(height: 0)
                        .background(alignment: .bottom) {
                            LinearGradient(colors: [color.opacity(0.9), color.opacity(0.6), color.opacity(0)], startPoint: .top, endPoint: .bottom)
                                .ignoresSafeArea(.container, edges: .top)
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
        }
    }
}

extension View {
    func themedScreenBackground(_ color: Color) -> some View {
        modifier(ThemedScreenBackgroundModifier(color: color))
    }
}
