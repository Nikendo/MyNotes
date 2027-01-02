//
//  AppSettings.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 19.02.2024.
//

import Combine
import SwiftUI
import os

@MainActor
final class AppSettings: ObservableObject {
    @Published var notesOrder: NotesOrder
    @Published var appTheme: AppTheme

    nonisolated private static let logger = Logger(subsystem: "com.nikendo.app.MyNotes", category: "AppSettings")
    private var cancellables: Set<AnyCancellable> = []

    init() {
        notesOrder = NotesOrder(rawValue: UserDefaults.standard.integer(forKey: "notes_order")) ?? .reversed
        appTheme = AppTheme(rawValue: UserDefaults.standard.string(forKey: "app_theme") ?? "summer") ?? .summer
        setupBindings()
    }

    private func setupBindings() {
        $notesOrder.sink { order in
            UserDefaults.standard.set(order.rawValue, forKey: "notes_order")
        }
        .store(in: &cancellables)

        $appTheme.dropFirst().sink { [weak self] theme in
            UserDefaults.standard.set(theme.rawValue, forKey: "app_theme")
            self?.changeAppIcon(theme)
        }
        .store(in: &cancellables)
    }

    private func changeAppIcon(_ theme: AppTheme) {
        let application = UIApplication.shared
        guard application.supportsAlternateIcons, application.alternateIconName != theme.iconName else { return }
        application.setAlternateIconName(theme.iconName) { error in
            guard let error else { return }
            Self.logger.error("Failed to change the app icon: \(error.localizedDescription, privacy: .public)")
        }
    }

    enum NotesOrder: Int, CaseIterable {
        case reversed, forwarded
    }

    enum AppTheme: String, CaseIterable {
        case spring, summer, autumn, winter

        var name: String {
            switch self {
            case .spring: String(localized: L10n.Theme.spring)
            case .summer: String(localized: L10n.Theme.summer)
            case .autumn: String(localized: L10n.Theme.autumn)
            case .winter: String(localized: L10n.Theme.winter)
            }
        }

        var iconName: String {
            switch self {
            case .spring: "SpringAppIcon"
            case .summer: "SummerAppIcon"
            case .autumn: "AutumnAppIcon"
            case .winter: "WinterAppIcon"
            }
        }

        var image: Image {
            switch self {
            case .spring: Image(.landscapeSpring)
            case .summer: Image(.landscapeSummer)
            case .autumn: Image(.landscapeAutumn)
            case .winter: Image(.landscapeWinter)
            }
        }
    
        var backgroundColor: Color {
            switch self {
            case .spring: SpringColors.background
            case .summer: SummerColors.background
            case .autumn: AutumnColors.background
            case .winter: WinterColors.background
            }
        }
    
        var primaryContainerColor: Color {
            switch self {
            case .spring: SpringColors.primaryContrainer
            case .summer: SummerColors.primaryContrainer
            case .autumn: AutumnColors.primaryContrainer
            case .winter: WinterColors.primaryContrainer
            }
        }
    
        var onPrimaryContainerColor: Color {
            switch self {
            case .spring: SpringColors.onPrimaryContrainer
            case .summer: SummerColors.onPrimaryContrainer
            case .autumn: AutumnColors.onPrimaryContrainer
            case .winter: WinterColors.onPrimaryContrainer
            }
        }

        var onSecondaryContainerColor: Color {
            switch self {
            case .spring: SpringColors.onSecondaryContrainer
            case .summer: SummerColors.onSecondaryContrainer
            case .autumn: AutumnColors.onSecondaryContrainer
            case .winter: WinterColors.onSecondaryContrainer
            }
        }

        /// Text drawn straight on `backgroundColor`. Picked per theme for at least 4.5:1 contrast with it.
        var onBackgroundColor: Color {
            switch self {
            case .spring: SpringColors.onPrimaryContrainer
            case .summer: SummerColors.onBackground
            case .autumn: AutumnColors.onSecondaryContrainer
            case .winter: WinterColors.onPrimaryContrainer
            }
        }

        var accentColor: Color {
            switch self {
            case .spring: SpringColors.onSecondaryContrainer
            case .summer: SummerColors.background
            case .autumn: AutumnColors.background
            case .winter: WinterColors.onSecondaryContrainer
            }
        }

        var containerAccentColor: Color {
            switch self {
            case .autumn: AutumnColors.onPrimaryContrainer
            case .spring, .summer, .winter: accentColor
            }
        }

        var containerColorScheme: ColorScheme {
            switch self {
            case .autumn: .dark
            case .spring, .summer, .winter: .light
            }
        }

        var newNoteButtonForegroundColor: Color {
            switch self {
            case .spring: SpringColors.onPrimaryContrainer
            case .summer: SummerColors.onPrimaryContrainer
            case .autumn: AutumnColors.background
            case .winter: .white
            }
        }

        var noteDateRectangleColor: Color {
            switch self {
            case .spring: SpringColors.dateBackground
            case .summer: SummerColors.dateBackground
            case .autumn: AutumnColors.dateBackground
            case .winter: WinterColors.dateBackground
            }
        }

        var newNoteButtonBackgroundColor: Color {
            switch self {
            case .spring: SpringColors.newNoteButtonContainer
            case .summer: SummerColors.newNoteButtonContainer
            case .autumn: AutumnColors.newNoteButtonContainer
            case .winter: WinterColors.newNoteButtonContainer
            }
        }
    }
}

protocol Colors {
    static var background: Color { get }
    static var primaryContrainer: Color { get }
    static var onPrimaryContrainer: Color { get }
    static var onSecondaryContrainer: Color { get }
    static var dateBackground: Color { get }
    static var newNoteButtonContainer: Color { get }
}

enum SpringColors: Colors {
    static var background: Color { Color(.springBackground) }
    static var primaryContrainer: Color { Color(.springPrimaryContainer) }
    static var onPrimaryContrainer: Color { Color(.springOnPrimaryContainer) }
    static var onSecondaryContrainer: Color { Color(.springOnSecondaryContainer) }
    static var dateBackground: Color { Color(.springDateBackground) }
    static var newNoteButtonContainer: Color { Color(.springNewNoteButtonContainer) }
}

enum SummerColors: Colors {
    static var background: Color { Color(.summerBackground) }
    static var onBackground: Color { Color(.summerOnBackground) }
    static var primaryContrainer: Color { Color(.summerPrimaryContainer) }
    static var onPrimaryContrainer: Color { Color(.summerOnPrimaryContainer) }
    static var onSecondaryContrainer: Color { Color(.summerOnSecondaryContainer) }
    static var dateBackground: Color { Color(.summerDateBackground) }
    static var newNoteButtonContainer: Color { Color(.summerNewNoteButtonContainer) }
}

enum AutumnColors: Colors {
    static var background: Color { Color(.autumnBackground) }
    static var primaryContrainer: Color { Color(.autumnPrimaryContainer) }
    static var onPrimaryContrainer: Color { Color(.autumnOnPrimaryContainer) }
    static var onSecondaryContrainer: Color { Color(.autumnOnSecondaryContainer) }
    static var dateBackground: Color { Color(.autumnDateBackground) }
    static var newNoteButtonContainer: Color { Color(.autumnNewNoteButtonContainer) }
}

enum WinterColors: Colors {
    static var background: Color { Color(.winterBackground) }
    static var primaryContrainer: Color { Color(.winterPrimaryContainer) }
    static var onPrimaryContrainer: Color { Color(.winterOnPrimaryContainer) }
    static var onSecondaryContrainer: Color { Color(.winterOnSecondaryContainer) }
    static var dateBackground: Color { Color(.winterDateBackground) }
    static var newNoteButtonContainer: Color { Color(.winterNewNoteButtonContainer) }
}
