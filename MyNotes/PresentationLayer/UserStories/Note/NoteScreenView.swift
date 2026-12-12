//
//  NoteScreenView.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 29.01.2023.
//

import SwiftUI

struct NoteScreenView: View {

  // MARK: - Environments

  @EnvironmentObject private var appSettings: AppSettings
  @Environment(\.dismiss) var dismiss

  // MARK: - Private Properties

  @StateObject private var viewModel: NoteScreenViewModel
    
  // MARK: - Init

  init(viewModel: @autoclosure @escaping () -> NoteScreenViewModel) {
    _viewModel = StateObject(wrappedValue: viewModel())
  }

  // MARK: - Body

  var body: some View {
    ZStack {
      backgroundView
      contentView
    }
    .hideKeyboardOnTap()
    .onAppear(perform: viewModel.bindInput)
    .onReceive(viewModel.$destination) { destination in
      switch destination {
      case .save, .cancel: dismiss()
      case .none: break
      }
    }
    .navigationBarBackButtonHidden()
  }
}

private extension NoteScreenView {

  // MARK: - Subviews

  var backgroundView: some View {
    appSettings.appTheme.primaryContainerColor.ignoresSafeArea()
  }

  var contentView: some View {
    ScrollView {
      VStack {
        headerView
        subheaderView
        textsView
        Spacer()
      }
    }
  }

  var headerView: some View {
    HStack {
      Button(L10n.NoteScreen.close, systemImage: SystemIcons.close.name, action: viewModel.cancel)
        .foregroundStyle(appSettings.appTheme.onPrimaryContainerColor)
        .labelStyle(.iconOnly)
        .padding()
        .accessibilityIdentifier(A11y.NoteScreen.closeButtonID)
      
      Spacer()
      
      Button(
        viewModel.noteViewState == .preview ? L10n.NoteScreen.edit : L10n.NoteScreen.save,
        systemImage: viewModel.noteViewState == .preview ? SystemIcons.edit.name : SystemIcons.accept.name,
        action: viewModel.noteViewState == .preview ? viewModel.switchToEditMode : viewModel.save      )
      .foregroundStyle(appSettings.appTheme.onPrimaryContainerColor.opacity(viewModel.canSave ? 1.0 : 0.6))
      .labelStyle(.titleAndIcon)
      .padding()
      .disabled(!viewModel.canSave)
      .accessibilityIdentifier(A11y.NoteScreen.editOrSaveButtonID)
    }
  }

  var subheaderView: some View {
    HStack(spacing: 0) {
      datePickerView
      Spacer()
      moodPickerView
    }
  }

  var datePickerView: some View {
    DatePicker(
      selection: $viewModel.date,
      displayedComponents: .date,
      label: {
        EmptyView()
      }
    )
    .labelsHidden()
    .padding()
    .tint(appSettings.appTheme.onPrimaryContainerColor)
    .disabled(viewModel.noteViewState == .preview)
    .accessibilityLabel(A11y.NoteScreen.dateLabel)
    .accessibilityIdentifier(A11y.NoteScreen.datePickerID)
  }

  var moodPickerView: some View {
    Picker(
      selection: $viewModel.mood,
      content: {
        ForEach(Mood.allCases, id: \.self) {
          Text($0.rawValue)
            .font(.system(size: 20))
            .accessibilityLabel(A11y.Mood.label(for: $0))
        }
      },
      label: {
        ZStack {
          Circle().opacity(0.1)
            .frame(maxWidth: 40)
          Text(viewModel.mood.rawValue)
            .font(.system(size: 20))
        }
        .padding()
      }
    )
    .accentColor(appSettings.appTheme.onPrimaryContainerColor)
    .disabled(viewModel.noteViewState == .preview)
    .accessibilityLabel(A11y.NoteScreen.moodLabel)
    .accessibilityValue(A11y.Mood.label(for: viewModel.mood))
    .accessibilityIdentifier(A11y.NoteScreen.moodPickerID)
  }

  var textsView: some View {
    VStack(alignment: .leading) {
      titleView
      messageView
    }
    .padding(.horizontal)
    .fixedSize(horizontal: false, vertical: true)
  }

  var titleView: some View {
    TextField(L10n.NoteScreen.titlePlaceholder, text: $viewModel.title, axis: .vertical)
      .font(.title)
      .fontWeight(.semibold)
      .foregroundStyle(appSettings.appTheme.onPrimaryContainerColor)
      .scrollContentBackground(.hidden)
      .lineLimit(1...5)
      .disabled(viewModel.noteViewState == .preview)
      .padding(.top, 8)
      .padding(.leading, 4)
      .accessibilityIdentifier(A11y.NoteScreen.titleFieldID)
  }

  var messageView: some View {
    TextField(L10n.NoteScreen.messagePlaceholder, text: $viewModel.message, axis: .vertical)
      .font(.body)
      .fontWeight(.semibold)
      .foregroundStyle(appSettings.appTheme.onSecondaryContainerColor)
      .scrollContentBackground(.hidden)
      .disabled(viewModel.noteViewState == .preview)
      .padding(.top, 8)
      .padding(.leading, 4)
      .accessibilityIdentifier(A11y.NoteScreen.messageFieldID)
  }
}

import SwiftData

#Preview {
  let modelContext = ModelContext(previewContainer)
  let repository: NoteRepository = NoteRepositoryImpl(modelContext: ModelContext(previewContainer))
  let saveNoteUseCase: SaveNoteUseCase = SaveNoteUseCaseImpl(repository: NoteRepositoryImpl(modelContext: ModelContext(previewContainer)))

  let view = NoteScreenBuilder(
    saveNoteUseCase: saveNoteUseCase,
    note: NoteEntityMock.mock,
    isPreview: true
  )
    .build()
    .environmentObject(AppSettings())

  return view
}
