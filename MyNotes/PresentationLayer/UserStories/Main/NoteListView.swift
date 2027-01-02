//
//  NoteListView.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 11.10.2024.
//

import SwiftUI

struct NoteListView: View {
    @EnvironmentObject private var appSettings: AppSettings
    @StateObject private var viewModel: NoteListViewModel
    private let saveNoteUseCase: SaveNoteUseCase
  
    init(viewModel: NoteListViewModel, saveNoteUseCase: SaveNoteUseCase) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.saveNoteUseCase = saveNoteUseCase
    }
  
    var body: some View {
        NavigationStack(path: $viewModel.navigationPath) {
            List {
                Group {
                    contentHeaderView
                    if let emptyState = viewModel.emptyState {
                        emptyStateView(emptyState)
                    } else {
                        notesList
                    }
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            .navigationDestination(for: NoteListViewModel.NavigationCase.self) { navCase in
                switch navCase {
                case let .note(note):
                    NoteScreenBuilder(saveNoteUseCase: saveNoteUseCase, note: note, isPreview: true).build()
                case .newNote:
                    NoteScreenBuilder(saveNoteUseCase: saveNoteUseCase).build()
                }
            }
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .listRowSpacing(16)
            .alert(
                Text(L10n.NoteList.deleteConfirmationTitle),
                isPresented: isDeleteConfirmationPresented,
                presenting: viewModel.noteToDelete
            ) { note in
                Button(role: .destructive) {
                    Task { await viewModel.confirmDelete(note: note) }
                } label: {
                    Text(L10n.NoteList.delete)
                }
                .accessibilityIdentifier(A11y.NoteList.confirmDeleteButtonID)
                Button(role: .cancel) {
                    viewModel.cancelDelete()
                } label: {
                    Text(L10n.NoteList.cancel)
                }
            } message: { _ in
                Text(L10n.NoteList.deleteConfirmationMessage)
            }
            .alert(Text(L10n.NoteList.deleteErrorTitle), isPresented: $viewModel.isDeleteErrorPresented) {
            } message: {
                Text(L10n.NoteList.deleteErrorMessage)
            }
            .themedScreenBackground(appSettings.appTheme.backgroundColor)
            .noteListTopBar(appTheme: $appSettings.appTheme, notesOrder: $appSettings.notesOrder)
            .searchable(
                text: $viewModel.searchableText,
                prompt: Text(L10n.NoteList.searchPlaceholder),
                primaryActionTint: appSettings.appTheme.newNoteButtonBackgroundColor,
                backgroundColor: appSettings.appTheme.backgroundColor,
                glassTint: appSettings.appTheme.primaryContainerColor
            ) {
                NewNoteButton(foregroundColor: appSettings.appTheme.newNoteButtonForegroundColor) {
                    viewModel.navigateToNewNote()
                }
            }
            .environment(\.colorScheme, .light)
        }
        .preferredColorScheme(viewModel.navigationPath.isEmpty ? .light : appSettings.appTheme.containerColorScheme)
        .hideKeyboardOnTap()
    }
  
    private var contentHeaderView: some View {
        appSettings.appTheme.image
            .resizable()
            .scaledToFit()
    }
  
    @ViewBuilder private var notesList: some View {
        let notes = appSettings.notesOrder == .reversed ? viewModel.notes.reversed() : viewModel.notes
        let yearSeparators = NoteListViewModel.yearSeparators(for: notes)
        ForEach(notes, id: \.id) { note in
            if let date = yearSeparators[note.id] {
                yearSeparator(date)
            }
            Button {
                viewModel.navigateToExistedNote(note: note)
            } label: {
                NoteCellView(note: note)
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .accessibilityIdentifier(A11y.NoteList.noteCellID)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(
                        action: { viewModel.requestDelete(note: note) },
                        label: { Label { Text(L10n.NoteList.delete) } icon: { deleteIcon } }
                    )
                    .labelStyle(.iconOnly)
                    .tint(deleteTint)
                }
        }
    }

    private var deleteIcon: Image {
        if #available(iOS 26.0, *) {
            Image(systemName: "trash")
        } else {
            Image(uiImage: Self.roundDeleteIcon)
        }
    }

    private static let roundDeleteIcon: UIImage = {
        let bounds = CGRect(x: 0, y: 0, width: 50, height: 50)
        let configuration = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        let symbol = UIImage(systemName: "trash.fill", withConfiguration: configuration)?
            .withTintColor(.white, renderingMode: .alwaysOriginal)
        return UIGraphicsImageRenderer(bounds: bounds).image { _ in
            UIColor.systemRed.setFill()
            UIBezierPath(ovalIn: bounds).fill()
            guard let symbol else { return }
            symbol.draw(at: CGPoint(x: bounds.midX - symbol.size.width / 2, y: bounds.midY - symbol.size.height / 2))
        }
        .withRenderingMode(.alwaysOriginal)
    }()

    private var deleteTint: Color {
        if #available(iOS 26.0, *) { .red } else { .clear }
    }

    private func yearSeparator(_ date: Date) -> some View {
        HStack(spacing: 12) {
            separatorLine
            Text(date, format: .dateTime.year())
                .font(.headline)
                .fixedSize()
            separatorLine
        }
        .foregroundStyle(appSettings.appTheme.onBackgroundColor)
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier(A11y.NoteList.yearSeparatorID)
    }

    private var separatorLine: some View {
        Rectangle()
            .frame(height: 1)
            .opacity(0.5)
            .accessibilityHidden(true)
    }

    private func emptyStateView(_ emptyState: NoteListViewModel.EmptyState) -> some View {
        let title: LocalizedStringResource
        let message: LocalizedStringResource
        let systemImage: String
        switch emptyState {
        case .noNotes:
            title = L10n.NoteList.emptyTitle
            message = L10n.NoteList.emptyMessage
            systemImage = "square.and.pencil"
        case let .noSearchResults(query):
            title = L10n.NoteList.noSearchResultsTitle
            message = L10n.NoteList.noSearchResultsMessage(query)
            systemImage = "magnifyingglass"
        }
        return ContentUnavailableView {
            Label { Text(title) } icon: { Image(systemName: systemImage) }
        } description: {
            Text(message)
        }
        .foregroundStyle(appSettings.appTheme.onBackgroundColor)
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(A11y.NoteList.emptyStateID)
    }

    private var isDeleteConfirmationPresented: Binding<Bool> {
        Binding(
            get: { viewModel.noteToDelete != nil },
            set: { isPresented in
                if !isPresented { viewModel.cancelDelete() }
            }
        )
    }
}

import SwiftData

#Preview {
    let repository: NoteRepository = NoteRepositoryImpl(modelContext: ModelContext(previewContainer))
    let navPath: NavigationPath = NavigationPath()
    let view = NavigationStack {
        NoteListView(
            viewModel: NoteListViewModel(
                model: NoteListModel(
                    fetchAllNotesUseCase: FetchAllNotesUseCaseImpl(repository: repository),
                    deleteNoteUseCase: DeleteNoteUseCaseImpl(repository: repository)
                ),
                navigationPath: navPath
            ),
            saveNoteUseCase: SaveNoteUseCaseImpl(repository: repository)
        )
    }
    .environmentObject(AppSettings())

    return view
}
