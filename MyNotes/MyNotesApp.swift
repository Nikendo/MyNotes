//
//  MyNotesApp.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 25.12.2022.
//

import SwiftUI

@main
struct MyNotesApp: App {
    @StateObject var appSettings = AppSettings()
    @State private var storage = StorageState.load()

    var body: some Scene {
        WindowGroup {
            Group {
                switch storage {
                case let .ready(repository):
                    ContentView(repository: repository)
                case .failed:
                    StorageErrorView {
                        storage = StorageState.load()
                    }
                }
            }
            .tint(appSettings.appTheme.accentColor)
        }
        .environmentObject(appSettings)
    }
}
