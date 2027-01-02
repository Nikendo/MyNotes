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
    @ScaledMetric(relativeTo: .title3) private var moodCircleSize: CGFloat = 40
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
        .alert(Text(L10n.NoteScreen.saveErrorTitle), isPresented: $viewModel.isSaveErrorPresented) {
        } message: {
            Text(L10n.NoteScreen.saveErrorMessage)
        }
        .tint(appSettings.appTheme.containerAccentColor)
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
                Group {
                    subheaderView
                    textsView
                }
                .environment(\.colorScheme, appSettings.appTheme.containerColorScheme)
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
                .alert(
                    Text(L10n.NoteScreen.discardConfirmationTitle),
                    isPresented: $viewModel.isDiscardConfirmationPresented
                ) {
                    Button(role: .destructive, action: viewModel.discardChanges) {
                        Text(L10n.NoteScreen.discard)
                    }
                    .accessibilityIdentifier(A11y.NoteScreen.confirmDiscardButtonID)
                    Button(role: .cancel) {} label: {
                        Text(L10n.NoteScreen.keepEditing)
                    }
                } message: {
                    Text(L10n.NoteScreen.discardConfirmationMessage)
                }
      
            Spacer()
      
            // At accessibility text sizes the title wraps by syllables, so only the icon is shown.
            // VoiceOver still reads the title, and Large Content Viewer shows it on long press.
            if dynamicTypeSize.isAccessibilitySize {
                editOrSaveButton
                    .labelStyle(.iconOnly)
                    .accessibilityShowsLargeContentViewer()
            } else {
                editOrSaveButton
                    .labelStyle(.titleAndIcon)
            }
        }
    }

    var editOrSaveButton: some View {
        Button(
            viewModel.noteViewState == .preview ? L10n.NoteScreen.edit : L10n.NoteScreen.save,
            systemImage: viewModel.noteViewState == .preview ? SystemIcons.edit.name : SystemIcons.accept.name,
            action: {
                if viewModel.noteViewState == .preview {
                    viewModel.switchToEditMode()
                } else {
                    viewModel.save()
                }
            }
        )
        .foregroundStyle(appSettings.appTheme.onPrimaryContainerColor.opacity(viewModel.canSave ? 1.0 : 0.6))
        .padding()
        .disabled(!viewModel.canSave)
        .accessibilityIdentifier(A11y.NoteScreen.editOrSaveButtonID)
    }

    @ViewBuilder var subheaderView: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                datePickerView
                moodPickerView
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(spacing: 0) {
                datePickerView
                Spacer()
                moodPickerView
            }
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
        .tint(appSettings.appTheme.containerAccentColor)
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
                        .accessibilityLabel(A11y.Mood.label(for: $0))
                }
            },
            label: {
                ZStack {
                    Circle().opacity(0.1)
                        .frame(width: moodCircleSize, height: moodCircleSize)
                    Text(viewModel.mood.rawValue)
                        .font(.title3)
                }
                .padding()
            }
        )
        .tint(appSettings.appTheme.onPrimaryContainerColor)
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
