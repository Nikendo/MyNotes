//
//  NoteCellView.swift
//  MyNotes
//
//  Created by Shmatov Nikita on 26.12.2022.
//

import SwiftUI

struct NoteCellView: View {
    @EnvironmentObject private var appSettings: AppSettings
    let note: Note

    @ScaledMetric(relativeTo: .largeTitle) private var dayFontSize: CGFloat = 48
    @ScaledMetric(relativeTo: .largeTitle) private var dayMarkHeight: CGFloat = 16
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        contentView
            .padding()
            .background(appSettings.appTheme.primaryContainerColor)
            .cornerRadius(12)
            .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var contentView: some View {
        VStack(spacing: 8) {
            topSection
            bottomSection
        }
    }

    @ViewBuilder private var topSection: some View {
        // At accessibility text sizes the date takes the whole width, so the mood goes on its own line.
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                dateView
                moodView
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .top) {
                dateView
                Spacer()
                moodView
            }
        }
    }

    @ViewBuilder private var dateView: some View {
        let day = Text(note.date.formatted(Date.FormatStyle().day(isMonthFirst ? .defaultDigits : .twoDigits)))
            // Scaled with Dynamic Type through @ScaledMetric: no text style is this large.
            .font(.system(size: dayFontSize, weight: .semibold))
            .background(alignment: .bottom) {
                Rectangle()
                    .frame(height: dayMarkHeight)
                    .foregroundColor(appSettings.appTheme.noteDateRectangleColor)
                    .padding(.bottom, 4)
            }
        let month = Text(note.date.formatted(.verbatim("\(month: .wide)", locale: locale, timeZone: .current, calendar: .current)))
            .font(.title2.weight(.semibold))
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                if isMonthFirst {
                    month
                    day
                } else {
                    day
                    month
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                if isMonthFirst {
                    month
                    day
                } else {
                    day
                    month
                }
            }
        }
        .foregroundColor(appSettings.appTheme.onPrimaryContainerColor)
    }

    private var isMonthFirst: Bool {
        locale.language.languageCode == .japanese
    }

    @ViewBuilder private var moodView: some View {
        Text(note.mood.rawValue)
            .accessibilityLabel(A11y.Mood.label(for: note.mood))
    }

    @ViewBuilder private var bottomSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            titleView
            messageView
        }
        .frame(
            minWidth: 0,
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    @ViewBuilder private var titleView: some View {
        Text(!note.title.isEmpty ? note.title : note.message)
            .font(.title)
            .foregroundColor(appSettings.appTheme.onPrimaryContainerColor)
    }

    @ViewBuilder private var messageView: some View {
        if !note.title.isEmpty {
            Text(note.message)
                .font(.subheadline)
                .foregroundColor(appSettings.appTheme.onSecondaryContainerColor)
                // A preview: the whole note opens on tap. Replaces the old fixed cell height that clipped large text.
                .lineLimit(5)
        } else {
            EmptyView()
        }
    }
}

struct NoteView_Previews: PreviewProvider {
    static var previews: some View {
        NoteCellView(note: NoteEntityMock.mock)
    }
}
