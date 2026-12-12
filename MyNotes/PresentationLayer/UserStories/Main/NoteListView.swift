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
          notesList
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
      .confirmationDialog(
        Text(L10n.NoteList.deleteConfirmationTitle),
        isPresented: isDeleteConfirmationPresented,
        titleVisibility: .visible,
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
      .background(appSettings.appTheme.backgroundColor)
      .ignoresSafeArea(.container)
      .customNavigationBar(searchableText: $viewModel.searchableText)
      .customBottomNavigationbar {
        viewModel.navigateToNewNote()
      }
    }
    .hideKeyboardOnTap()
  }
  
  private var contentHeaderView: some View {
    appSettings.appTheme.image
      .resizable()
      .scaledToFit()
  }
  
  private var notesList: some View {
    ForEach(appSettings.notesOrder == .reversed ? viewModel.notes.reversed() : viewModel.notes, id: \.id) { note in
      NoteCellView(note: note)
        .padding(.horizontal)
        .onTapGesture {
          viewModel.navigateToExistedNote(note: note)
        }
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(A11y.NoteList.noteCellID)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
          Button(
            action: { viewModel.requestDelete(note: note) },
            label: { Label(L10n.NoteList.delete, systemImage: "trash") }
          )
          .labelStyle(.iconOnly)
          .tint(appSettings.appTheme.backgroundColor)
        }
    }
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
