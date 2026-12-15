import Foundation

extension EventViewModel {
    func canEditRetrospective(in eventId: UUID, actorMemberId: UUID? = nil) -> Bool {
        guard let event = event(for: eventId),
              event.planning.features.contains(.postEventSummary) else { return false }
        let access = event.planning.access
        if let actorMemberId {
            return access.can(.editEventDetails, memberId: actorMemberId)
        }
        return access.ownerMemberId == nil && access.members.isEmpty
    }

    @discardableResult
    func saveRetrospective(
        _ retrospective: EventRetrospective,
        in eventId: UUID,
        actorMemberId: UUID? = nil
    ) -> Bool {
        guard canEditRetrospective(in: eventId, actorMemberId: actorMemberId),
              let index = indexOfEvent(eventId) else { return false }
        let previous = events[index]
        let updated = retrospective.trimmed
        guard previous.planning.retrospective != updated else { return true }
        // Reflection notes remain editable after settlement; no financial fields change.
        events[index].planning.retrospective = updated
        events[index].planning.recordActivity(
            targetType: "retrospective",
            actionKey: "retrospective.updated",
            actorMemberId: actorMemberId
        )
        guard saveEvents() else {
            events[index] = previous
            return false
        }
        return true
    }
}
