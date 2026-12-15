import XCTest
@testable import KanjiHelper

final class EventRetrospectiveTests: XCTestCase {
    func testNotesRoundTripButAreNotCopiedToAnotherEvent() throws {
        var event = Event(title: "Dinner")
        event.planning.retrospective = EventRetrospective(
            highlights: "Good service",
            improvements: "Book earlier",
            thankYouMessage: "Thank you!"
        )
        let restored = try JSONDecoder().decode(Event.self, from: JSONEncoder().encode(event))
        XCTAssertEqual(restored.planning.retrospective, event.planning.retrospective)
        let copied = restored.planning.duplicated(using: [:], partMap: [:])
        XCTAssertEqual(copied.retrospective, EventRetrospective())
    }

    func testSharedTextExcludesPrivateContentAndDisabledFeatures() {
        var event = Event(title: "Dinner", memo: "PRIVATE EVENT NOTE")
        event.expenses = [Expense(title: "Food", amount: 987_654)]
        event.planning.retrospective = EventRetrospective(
            highlights: "PRIVATE HIGHLIGHTS",
            improvements: "PRIVATE IMPROVEMENTS",
            thankYouMessage: "Thanks for coming!"
        )
        event.planning.tasks = [EventTask(title: "PRIVATE TASK", isPrivate: true)]
        event.planning.features = EventFeatureConfiguration(enabled: [.postEventSummary])
        for language in AppLanguage.allCases {
            let shared = event.wrapUpShareText(for: language)
            XCTAssertTrue(shared.contains("Thanks for coming!"), language.rawValue)
            XCTAssertFalse(shared.contains("PRIVATE"), language.rawValue)
            XCTAssertFalse(shared.contains("987"), language.rawValue)
            XCTAssertFalse(shared.contains(language.wrapUpText(.payments)), language.rawValue)
        }
    }

    func testSharedTextWithEnabledFeaturesContainsOnlySummaryAndThanks() {
        var event = Event(title: "Dinner", location: "Cafe", memo: "PRIVATE EVENT NOTE")
        event.expenses = [Expense(title: "PRIVATE EXPENSE", amount: 1_640)]
        event.participants[0].name = "PRIVATE PARTICIPANT"
        event.planning.features = EventFeatureConfiguration(enabled: [
            .postEventSummary, .expenseTracking, .settlement, .tasksAndItems
        ])
        event.planning.tasks = [EventTask(title: "PRIVATE TASK", isPrivate: true)]
        event.planning.retrospective = EventRetrospective(
            highlights: "PRIVATE HIGHLIGHTS", improvements: "PRIVATE IMPROVEMENTS",
            thankYouMessage: "  Thanks!\n"
        )
        for language in AppLanguage.allCases {
            let shared = event.wrapUpShareText(for: language)
            let expected = [
                "Dinner", event.scheduleText(for: language, includeYear: true), "Cafe",
                "\(language.wrapUpText(.plannedPeople)): 1",
                "\(language.wrapUpText(.recordedExpenses)): \(event.currency.formatted(minorUnits: 1_640))",
                "\(language.wrapUpText(.payments)): \(event.settlementStatusText(for: language))",
                "", "Thanks!"
            ].joined(separator: "\n")
            XCTAssertEqual(shared, expected, language.rawValue)
            XCTAssertFalse(shared.contains("PRIVATE"), language.rawValue)
        }
    }

    @MainActor
    func testSavedNotesReloadAndRemainEditableAfterSettlement() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = JSONStorageService(directoryURL: directory)
        let profileId = UUID()
        var event = Event(title: "Dinner")
        event.expenses = [Expense(title: "Food", amount: 1_640)]
        // Seed only this test's directory, so profile loading cannot migrate real data.
        XCTAssertTrue(storage.save([event], filename: "events-\(profileId.uuidString).json"))
        let model = EventViewModel(storage: storage)
        model.switchProfile(to: profileId)
        EventLifecycleStore.shared.lock(event.id)
        defer { EventLifecycleStore.shared.removeState(for: event.id) }
        XCTAssertFalse(model.canEdit(event.id))
        XCTAssertTrue(model.canEditRetrospective(in: event.id))
        let draft = EventRetrospective(
            highlights: "  Good service\n", improvements: " Book earlier ", thankYouMessage: " Thanks! "
        )
        XCTAssertTrue(model.saveRetrospective(draft, in: event.id))
        let reopened = EventViewModel(storage: storage)
        reopened.switchProfile(to: profileId)
        var restored = try XCTUnwrap(reopened.event(for: event.id))
        XCTAssertEqual(restored.planning.retrospective, draft.trimmed)
        XCTAssertEqual(restored.expenses, event.expenses)
        XCTAssertEqual(restored.transfers, event.transfers)
        XCTAssertEqual(restored.participants, event.participants)
        XCTAssertEqual(restored.planning.activity.last?.actionKey, "retrospective.updated")
        let historyCount = restored.planning.activity.count
        XCTAssertTrue(reopened.saveRetrospective(draft, in: event.id))
        XCTAssertEqual(reopened.event(for: event.id)?.planning.activity.count, historyCount)
        XCTAssertTrue(reopened.saveRetrospective(EventRetrospective(), in: event.id))
        reopened.loadEvents()
        restored = try XCTUnwrap(reopened.event(for: event.id))
        XCTAssertEqual(restored.planning.retrospective, EventRetrospective())
        XCTAssertEqual(restored.expenses, event.expenses)
    }

    func testOpenTasksExcludeCompletedAndOrganizerOnlyTasks() {
        var event = Event(title: "Dinner")
        event.planning.tasks = [
            EventTask(title: "Open"),
            EventTask(title: "Done", status: .completed),
            EventTask(title: "Private", isPrivate: true)
        ]
        XCTAssertEqual(event.unfinishedPublicTaskCount, 1)
    }

    @MainActor
    func testSharedPolicyRequiresAuthorizedActorAndEnabledFeature() {
        let viewer = EventAccessMember(role: .viewer)
        let organizer = EventAccessMember(role: .coOrganizer)
        var event = Event(title: "Protected")
        event.planning.access = EventAccessPolicy(members: [viewer, organizer])
        let model = EventViewModel()
        model.events = [event]
        XCTAssertFalse(model.canEditRetrospective(in: event.id))
        XCTAssertFalse(model.canEditRetrospective(in: event.id, actorMemberId: viewer.id))
        XCTAssertTrue(model.canEditRetrospective(in: event.id, actorMemberId: organizer.id))
        XCTAssertFalse(model.saveRetrospective(
            EventRetrospective(improvements: "Not allowed"),
            in: event.id,
            actorMemberId: viewer.id
        ))
        XCTAssertEqual(model.events, [event])
        model.events[0].planning.features.set(.postEventSummary, enabled: false)
        XCTAssertFalse(model.canEditRetrospective(in: event.id, actorMemberId: organizer.id))
    }

    @MainActor
    func testFailedSaveRollsBackNotesAndHistory() {
        let event = Event(title: "Unsaved")
        let model = EventViewModel()
        // No storage profile is selected, so persistence must fail.
        model.events = [event]
        XCTAssertFalse(model.saveRetrospective(
            EventRetrospective(improvements: "Keep this draft"), in: event.id
        ))
        XCTAssertEqual(model.events, [event])
    }
}
