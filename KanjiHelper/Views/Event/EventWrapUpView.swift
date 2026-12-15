import SwiftUI

struct EventWrapUpView: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @EnvironmentObject private var profileStore: ProfileStore
    let eventId: UUID
    @State private var isEditing = false
    @State private var isCreatingNext = false

    private var language: AppLanguage { profileStore.activeLanguage }

    var body: some View {
        Group {
            if let event = viewModel.event(for: eventId),
               event.planning.features.contains(.postEventSummary) {
                content(event)
            } else {
                ContentUnavailableView(language.wrapUpText(.missingEvent), systemImage: "calendar")
            }
        }
        .navigationTitle(language.wrapUpText(.title))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ event: Event) -> some View {
        Form {
            if !event.hasEnded {
                Text(language.wrapUpText(.notEnded)).font(.caption).foregroundStyle(.secondary)
            }
            Section(language.wrapUpText(.overview)) {
                Text(event.displayTitle(for: language)).font(.headline)
                Text(event.scheduleText(for: language, includeYear: true))
                if !event.location.isEmpty { Text(event.location) }
                LabeledContent(language.wrapUpText(.plannedPeople), value: "\(event.calculationParticipantCount)")
                if event.planning.features.contains(.expenseTracking) {
                    LabeledContent(
                        language.wrapUpText(.recordedExpenses),
                        value: event.currency.formatted(minorUnits: event.totalExpenseAmount)
                    )
                }
                if event.planning.features.contains(.settlement) {
                    LabeledContent(language.wrapUpText(.payments), value: event.settlementStatusText(for: language))
                    LabeledContent(language.wrapUpText(.unpaidTransfers), value: "\(event.transfers.filter { !$0.isPaid }.count)")
                }
                if event.planning.features.contains(.tasksAndItems) {
                    LabeledContent(language.wrapUpText(.remainingTasks), value: "\(event.unfinishedPublicTaskCount)")
                }
            }
            Section {
                note(.highlights, event.planning.retrospective.highlights)
                note(.improvements, event.planning.retrospective.improvements)
            } footer: {
                Text(language.wrapUpText(.privateNotes))
            }
            Section {
                note(.thankYou, event.planning.retrospective.thankYouMessage)
            }
            Section {
                NavigationLink {
                    EventWrapUpSharePreview(text: event.wrapUpShareText(for: language), language: language)
                } label: {
                    Label(language.wrapUpText(.preview), systemImage: "square.and.arrow.up")
                }
                Button {
                    isCreatingNext = true
                } label: {
                    Label(language.wrapUpText(.nextEvent), systemImage: "calendar.badge.plus")
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if viewModel.canEditRetrospective(in: eventId) {
                    Button(language.wrapUpText(.edit)) { isEditing = true }
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            EventRetrospectiveEditor(event: event, language: language)
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $isCreatingNext) {
            EventCreateView(sourceEvent: event)
                .environmentObject(viewModel)
                .environmentObject(profileStore)
        }
    }

    private func note(_ key: EventWrapUpTextKey, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(language.wrapUpText(key)).font(.subheadline.bold())
            Text(value.isEmpty ? language.wrapUpText(.emptyNotes) : value)
                .foregroundStyle(value.isEmpty ? .secondary : .primary)
                .textSelection(.enabled)
        }
        .padding(.vertical, 4)
    }
}

private struct EventWrapUpSharePreview: View {
    let text: String
    let language: AppLanguage

    var body: some View {
        Form {
            Text(text).textSelection(.enabled)
            ShareLink(item: text) {
                Label(language.wrapUpText(.share), systemImage: "square.and.arrow.up")
            }
        }
        .navigationTitle(language.wrapUpText(.preview))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct EventRetrospectiveEditor: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @Environment(\.dismiss) private var dismiss
    let event: Event
    let language: AppLanguage
    @State private var draft: EventRetrospective
    @State private var saveFailed = false

    init(event: Event, language: AppLanguage) {
        self.event = event
        self.language = language
        _draft = State(initialValue: event.planning.retrospective)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    field(.highlights, text: $draft.highlights)
                    field(.improvements, text: $draft.improvements)
                } footer: {
                    Text(language.wrapUpText(.privateNotes))
                }
                Section {
                    field(.thankYou, text: $draft.thankYouMessage)
                } footer: {
                    Text(language.wrapUpText(.lockedNotes))
                }
            }
            .navigationTitle(language.wrapUpText(.edit))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.wrapUpText(.cancel)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.wrapUpText(.save)) {
                        if viewModel.saveRetrospective(draft, in: event.id) {
                            dismiss()
                        } else {
                            saveFailed = true
                        }
                    }
                }
            }
            .alert(language.wrapUpText(.saveFailed), isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func field(_ key: EventWrapUpTextKey, text: Binding<String>) -> some View {
        VStack(alignment: .leading) {
            Text(language.wrapUpText(key)).font(.subheadline.bold())
            TextField(language.eventText(.optional), text: text, axis: .vertical)
                .lineLimit(3...8)
        }
    }
}
