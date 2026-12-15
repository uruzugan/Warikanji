import Foundation

struct EventRetrospective: Codable, Equatable {
    var highlights = ""
    var improvements = ""
    var thankYouMessage = ""

    var trimmed: Self {
        Self(
            highlights: highlights.trimmingCharacters(in: .whitespacesAndNewlines),
            improvements: improvements.trimmingCharacters(in: .whitespacesAndNewlines),
            thankYouMessage: thankYouMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}

extension Event {
    var unfinishedPublicTaskCount: Int {
        planning.tasks.filter { !$0.isPrivate && $0.status != .completed }.count
    }

    func wrapUpShareText(for language: AppLanguage) -> String {
        var lines = [displayTitle(for: language), scheduleText(for: language, includeYear: true)]
        if !location.isEmpty { lines.append(location) }
        lines.append("\(language.wrapUpText(.plannedPeople)): \(calculationParticipantCount)")
        if planning.features.contains(.expenseTracking) {
            lines.append("\(language.wrapUpText(.recordedExpenses)): \(currency.formatted(minorUnits: totalExpenseAmount))")
        }
        if planning.features.contains(.settlement) {
            lines.append("\(language.wrapUpText(.payments)): \(settlementStatusText(for: language))")
        }
        let thanks = planning.retrospective.trimmed.thankYouMessage
        if !thanks.isEmpty { lines += ["", thanks] }
        return lines.joined(separator: "\n")
    }
}
