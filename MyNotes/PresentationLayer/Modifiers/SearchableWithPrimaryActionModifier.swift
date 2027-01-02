//
//  SearchableWithPrimaryActionModifier.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 13.10.2024.
//

import SwiftUI

struct SearchableWithPrimaryActionModifier<PrimaryAction: View>: ViewModifier {
    @Binding var text: String
    let prompt: Text
    let primaryActionTint: Color
    let backgroundColor: Color
    let glassTint: Color
    let primaryAction: PrimaryAction

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .modifier(
                    SystemSearchBarModifier(
                        text: $text,
                        prompt: prompt,
                        primaryActionTint: primaryActionTint,
                        primaryAction: primaryAction
                    )
                )
        } else {
            content
                .modifier(
                    FloatingSearchBarModifier(
                        text: $text,
                        prompt: prompt,
                        primaryActionTint: primaryActionTint,
                        backgroundColor: backgroundColor,
                        glassTint: glassTint,
                        primaryAction: primaryAction
                    )
                )
        }
    }
}

@available(iOS 26.0, *)
private struct SystemSearchBarModifier<PrimaryAction: View>: ViewModifier {
    @Binding var text: String
    let prompt: Text
    let primaryActionTint: Color
    let primaryAction: PrimaryAction

    @State private var isPresented = false
    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        content
            .scrollDismissesKeyboard(.immediately)
            .searchable(text: $text, isPresented: $isPresented, prompt: prompt)
            .searchFocused($isFocused)
            .onChange(of: isFocused) {
                if !isFocused && text.isEmpty {
                    isPresented = false
                }
            }
            .toolbar {
                DefaultToolbarItem(kind: .search, placement: .bottomBar)
                ToolbarSpacer(.fixed, placement: .bottomBar)
                ToolbarItem(placement: .bottomBar) {
                    primaryAction
                        .buttonStyle(.glassProminent)
                        .tint(primaryActionTint)
                }
            }
    }
}

private struct FloatingSearchBarModifier<PrimaryAction: View>: ViewModifier {
    @Binding var text: String
    let prompt: Text
    let primaryActionTint: Color
    let backgroundColor: Color
    let glassTint: Color
    let primaryAction: PrimaryAction

    @FocusState private var isFocused: Bool
    @State private var bottomSafeArea: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSearching: Bool { isFocused || !text.isEmpty }

    private var bottomPadding: CGFloat {
        if isFocused { return 12 }
        return bottomSafeArea > 0 ? -6 : 16
    }

    func body(content: Content) -> some View {
        content
            .scrollDismissesKeyboard(.immediately)
            .safeAreaInset(edge: .bottom, spacing: 0) { bar }
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { bottomSafeArea = $0 }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar(isFocused ? .hidden : .visible, for: .navigationBar)
            .animation(reduceMotion ? nil : .snappy, value: isSearching)
    }

    private var bar: some View {
        HStack(spacing: 12) {
            searchField
            if isSearching {
                cancelButton
            } else {
                primaryAction
                    .buttonStyle(FloatingCircleButtonStyle(tint: primaryActionTint, isProminent: true))
            }
        }
        .padding(.horizontal, isFocused ? 12 : 28)
        .padding(.top, 12)
        .padding(.bottom, bottomPadding)
        .background {
            LinearGradient(
                colors: [backgroundColor.opacity(0), backgroundColor.opacity(0.8)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .accessibilityHidden(true)
            TextField(text: $text, prompt: prompt.foregroundStyle(Color.primary.opacity(0.75))) { prompt }
                .focused($isFocused)
                .submitLabel(.search)
                .accessibilityAddTraits(.isSearchField)
                .accessibilityIdentifier(A11y.NoteList.searchFieldID)
            if !text.isEmpty {
                Button {
                    text = ""
                    isFocused = true
                } label: {
                    Label(A11y.NoteList.clearSearchLabel, systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(A11y.NoteList.clearSearchButtonID)
            }
        }
        .foregroundStyle(.primary)
        .padding(.leading, 18)
        .padding(.trailing, text.isEmpty ? 18 : 4)
        .frame(minHeight: 48)
        .contentShape(Capsule())
        .onTapGesture { isFocused = true }
        .floatingBarBackground(in: Capsule(), tint: glassTint)
    }

    private var cancelButton: some View {
        Button {
            text = ""
            isFocused = false
        } label: {
            Label(A11y.NoteList.closeSearchLabel, systemImage: "xmark")
        }
        .buttonStyle(FloatingCircleButtonStyle(tint: glassTint))
        .accessibilityIdentifier(A11y.NoteList.closeSearchButtonID)
    }
}

struct FloatingCircleButtonStyle: ButtonStyle {
    var size: CGFloat = 48
    let tint: Color
    var isProminent = false
    var font: Font = .title3

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .font(font)
            .imageScale(.medium)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .frame(width: size, height: size)
            .floatingBarBackground(in: Circle(), tint: tint, tintOpacity: isProminent ? 1 : 0.4)
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension View {
    func floatingBarBackground(in shape: some InsettableShape, tint: Color, tintOpacity: Double = 0.4) -> some View {
        background(tint.opacity(tintOpacity), in: shape)
            .background(.regularMaterial, in: shape)
            .overlay { shape.strokeBorder(.white.opacity(0.4), lineWidth: 1) }
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
    }

    func searchable(
        text: Binding<String>,
        prompt: Text,
        primaryActionTint: Color,
        backgroundColor: Color,
        glassTint: Color,
        @ViewBuilder primaryAction: () -> some View
    ) -> some View {
        modifier(
            SearchableWithPrimaryActionModifier(
                text: text,
                prompt: prompt,
                primaryActionTint: primaryActionTint,
                backgroundColor: backgroundColor,
                glassTint: glassTint,
                primaryAction: primaryAction()
            )
        )
    }
}
