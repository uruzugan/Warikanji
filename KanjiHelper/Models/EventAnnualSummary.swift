import Foundation

struct EventAnnualSummary: Equatable {
    let year: Int
    let events: [Event]
    let participantCount: Int
    let eventsWithExpensesCount: Int
    let settledEventCount: Int
    let expenseTotals: [AppCurrency: Int]

    init(
        year: Int,
        events allEvents: [Event],
        calendar: Calendar = .current
    ) {
        self.year = year
        events = allEvents.filter {
            calendar.component(.year, from: $0.date) == year
        }
        participantCount = events.reduce(0) {
            $0 + $1.calculationParticipantCount
        }
        eventsWithExpensesCount = events.filter {
            !$0.expenses.isEmpty
        }.count
        settledEventCount = events.filter {
            !$0.expenses.isEmpty
                && !$0.transfers.isEmpty
                && $0.transfers.allSatisfy(\.isPaid)
        }.count
        expenseTotals = events.reduce(into: [:]) { totals, event in
            guard event.totalExpenseAmount != 0 else { return }
            totals[event.currency, default: 0] += event.totalExpenseAmount
        }
    }

    var eventCount: Int { events.count }

    static func availableYears(
        from events: [Event],
        calendar: Calendar = .current,
        now: Date = Date()
    ) -> [Int] {
        var years = Set(events.map {
            calendar.component(.year, from: $0.date)
        })
        years.insert(calendar.component(.year, from: now))
        return years.sorted(by: >)
    }
}
