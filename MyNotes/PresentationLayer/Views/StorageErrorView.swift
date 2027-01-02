//
//  StorageErrorView.swift
//  MyNotes
//
//  Created by Nikita Shmatov on 12.12.2026.
//

import SwiftUI

/// Shown instead of the notes list when the persistent store cannot be opened.
struct StorageErrorView: View {
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label(L10n.StorageError.title, systemImage: "exclamationmark.triangle")
        } description: {
            Text(L10n.StorageError.message)
        } actions: {
            Button(L10n.StorageError.retry, action: retry)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier(A11y.StorageError.retryButtonID)
        }
    }
}

#Preview {
    StorageErrorView(retry: {})
}
