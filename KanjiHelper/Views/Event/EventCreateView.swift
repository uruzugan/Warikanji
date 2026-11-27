import SwiftUI

struct EventCreateView: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @EnvironmentObject private var profileStore: ProfileStore
    @Environment(\.dismiss) private var dismiss

    let sourceEvent: Event?

    @State private var title = ""
    @State private var eventType: EventType = .drinkingParty
    @State private var customEventTypeId: UUID?
    @State private var date = Date()
    @State private var endDate = Date().addingTimeInterval(60 * 60 * 2)
    @State private var location = ""
    @State private var memo = ""
    @State private var participantCount = 1
    @State private var participants: [EventParticipant] = []
    @State private var currency: AppCurrency = .jpy
    @State private var selectedTemplateId: UUID?
    @State private var selectedGroupName: String?
    @State private var featureOverride: EventFeatureConfiguration?
    @State private var usesSourceSetup = false
    @State private var hasLoadedDefaults = false

    private var language: AppLanguage { profileStore.activeLanguage }
    private var selectedTemplate: EventTemplateDefinition? {
        profileStore.activeEventTemplates.first { $0.id == selectedTemplateId }
    }
    private var availableCustomEventTypes: [CustomEventTypeDefinition] {
        var definitions = profileStore.activeCustomEventTypes
        let inheritedSnapshot = selectedTemplate?.customEventType
            ?? (usesSourceSetup ? sourceEvent?.customEventType : nil)
        if let inheritedSnapshot {
            definitions.removeAll { $0.id == inheritedSnapshot.id }
            definitions.insert(
                CustomEventTypeDefinition(
                    id: inheritedSnapshot.id,
                    name: inheritedSnapshot.name,
                    symbolName: inheritedSnapshot.symbolName,
                    features: featureOverride ?? EventType.custom.defaultFeatures,
                    createdAt: .distantPast,
                    updatedAt: .distantPast
                ),
                at: 0
            )
        }
        return definitions
    }
    private var selectedCustomEventType: CustomEventTypeDefinition? {
        availableCustomEventTypes.first {
            $0.id == customEventTypeId
        }
    }

    init(sourceEvent: Event? = nil) {
        self.sourceEvent = sourceEvent
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    EventCreateHero(
                        title: title,
                        eventType: eventType,
                        customEventType: eventType == .custom
                            ? selectedCustomEventType
                            : nil,
                        date: date,
                        participantCount: participantCount,
                        language: language
                    )

                    EventScheduleInfoCard(
                        title: $title,
                        startDate: $date,
                        endDate: $endDate,
                        location: $location,
                        language: language
                    )

                    EventReusePickerCard(
                        templates: profileStore.activeEventTemplates,
                        groups: profileStore.activeParticipantGroups,
                        selectedTemplateName: selectedTemplate?.name,
                        selectedGroupName: selectedGroupName,
                        language: language,
                        applyTemplate: apply,
                        applyGroup: apply
                    )

                    EventTypePickerCard(
                        eventType: $eventType,
                        customEventTypeId: $customEventTypeId,
                        customEventTypes: availableCustomEventTypes,
                        language: language
                    )
                    EventCurrencyCard(currency: $currency, language: language)
                    EventParticipantCountCard(
                        participantCount: $participantCount,
                        language: language,
                        minimumCount: max(1, participants.count)
                    )
                    EventMemoCard(memo: $memo, language: language)
                    saveButton
                }
                .padding()
                .padding(.bottom, 8)
            }
            .background(AppTheme.background)
            .navigationTitle(language.eventText(.newEvent))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.eventText(.cancel)) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadDefaultsIfNeeded()
            }
            .onChange(of: eventType) { oldValue, newValue in
                guard oldValue != newValue else { return }
                clearInheritedFeaturesIfNeeded()
            }
            .onChange(of: customEventTypeId) { oldValue, newValue in
                guard oldValue != newValue else { return }
                clearInheritedFeaturesIfNeeded()
            }
        }
        .tint(AppTheme.primary)
    }

    private var saveButton: some View {
        Button(action: save) {
            Label(language.eventText(.createEvent), systemImage: "sparkles")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(AppTheme.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 17))
        }
        .buttonStyle(.plain)
        .disabled(eventType == .custom && selectedCustomEventType == nil)
        .opacity(eventType == .custom && selectedCustomEventType == nil ? 0.45 : 1)
    }

    private func loadDefaultsIfNeeded() {
        guard !hasLoadedDefaults else { return }
        currency = profileStore.activeHomeCurrency
        if let sourceEvent { apply(sourceEvent) }
        hasLoadedDefaults = true
    }

    private func apply(_ source: Event) {
        let start = Date()
        let duration = max(0, source.endDate.timeIntervalSince(source.date))
        title = source.title
        eventType = source.eventType
        customEventTypeId = source.customEventType?.id
        date = start
        endDate = start.addingTimeInterval(duration)
        location = source.location
        memo = source.memo
        currency = source.currency
        participants = source.participants.compactMap { participant in
            let name = participant.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? nil : EventParticipant(name: name)
        }
        participantCount = max(source.expectedParticipantCount, participants.count, 1)
        featureOverride = source.planning.features
        usesSourceSetup = true
    }

    private func apply(_ template: EventTemplateDefinition) {
        selectedTemplateId = template.id
        usesSourceSetup = false
        title = template.defaultTitle
        eventType = template.eventType
        customEventTypeId = template.customEventType?.id
        location = template.location
        memo = template.memo
        currency = template.currency
        participantCount = max(
            template.expectedParticipantCount,
            participants.count,
            1
        )
        endDate = date.addingTimeInterval(
            TimeInterval(template.durationMinutes * 60)
        )
        featureOverride = template.features
    }

    private func apply(_ group: SavedParticipantGroup) {
        participants = group.members.map {
            EventParticipant(name: $0.name)
        }
        participantCount = max(participants.count, 1)
        selectedGroupName = group.name
    }

    private func clearInheritedFeaturesIfNeeded() {
        let templateMatches = selectedTemplate.map {
            $0.eventType == eventType
                && ($0.eventType != .custom
                    || $0.customEventType?.id == customEventTypeId)
        } ?? false
        let sourceMatches = usesSourceSetup && sourceEvent.map {
            $0.eventType == eventType
                && ($0.eventType != .custom
                    || $0.customEventType?.id == customEventTypeId)
        } == true

        guard !templateMatches, !sourceMatches else { return }
        selectedTemplateId = nil
        usesSourceSetup = false
        featureOverride = nil
    }

    private func save() {
        guard eventType != .custom || selectedCustomEventType != nil else { return }

        let features = featureOverride
            ?? selectedCustomEventType?.features
            ?? eventType.defaultFeatures
        let event = Event(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            endDate: endDate,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            memo: memo.trimmingCharacters(in: .whitespacesAndNewlines),
            eventType: eventType,
            customEventType: selectedCustomEventType?.snapshot,
            currency: currency,
            expectedParticipantCount: participantCount,
            participants: participants,
            planning: EventPlanningState(features: features)
        )

        if viewModel.addEvent(event) {
            dismiss()
        }
    }
}

#Preview {
    EventCreateView()
        .environmentObject(EventViewModel())
        .environmentObject(ProfileStore())
}
