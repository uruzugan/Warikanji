import Foundation

struct SavedGroupMember: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String

    init(id: UUID = UUID(), name: String = "") {
        self.id = id
        self.name = name
    }
}

struct SavedParticipantGroup: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var symbolName: String
    var members: [SavedGroupMember]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        symbolName: String = "person.3.fill",
        members: [SavedGroupMember] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.symbolName = Self.allowedSymbolNames.contains(symbolName)
            ? symbolName
            : "person.3.fill"
        self.members = members
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    static let allowedSymbolNames = [
        "person.3.fill", "person.2.fill", "figure.2.and.child.holdinghands",
        "house.fill", "building.2.fill", "briefcase.fill", "graduationcap.fill",
        "sportscourt.fill", "music.note", "gamecontroller.fill", "heart.fill",
        "star.fill"
    ]

    private enum CodingKeys: String, CodingKey {
        case id, name, symbolName, members, createdAt, updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        let savedSymbol = try container.decodeIfPresent(
            String.self,
            forKey: .symbolName
        ) ?? "person.3.fill"
        symbolName = Self.allowedSymbolNames.contains(savedSymbol)
            ? savedSymbol
            : "person.3.fill"
        members = try container.decodeIfPresent(
            [SavedGroupMember].self,
            forKey: .members
        ) ?? []
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            ?? createdAt
    }
}

struct EventTemplateDefinition: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var defaultTitle: String
    var eventType: EventType
    var customEventType: EventCustomTypeSnapshot?
    var location: String
    var memo: String
    var currency: AppCurrency
    var expectedParticipantCount: Int
    var durationMinutes: Int
    var features: EventFeatureConfiguration
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        defaultTitle: String = "",
        eventType: EventType = .other,
        customEventType: EventCustomTypeSnapshot? = nil,
        location: String = "",
        memo: String = "",
        currency: AppCurrency = .jpy,
        expectedParticipantCount: Int = 1,
        durationMinutes: Int = 120,
        features: EventFeatureConfiguration? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.defaultTitle = defaultTitle
        self.eventType = eventType
        self.customEventType = eventType == .custom ? customEventType : nil
        self.location = location
        self.memo = memo
        self.currency = currency
        self.expectedParticipantCount = max(1, expectedParticipantCount)
        self.durationMinutes = max(0, durationMinutes)
        self.features = features ?? eventType.defaultFeatures
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(event: Event, name: String) {
        self.init(
            name: name,
            defaultTitle: event.title,
            eventType: event.eventType,
            customEventType: event.customEventType,
            location: event.location,
            memo: event.memo,
            currency: event.currency,
            expectedParticipantCount: event.expectedParticipantCount,
            durationMinutes: max(
                0,
                Int(event.endDate.timeIntervalSince(event.date) / 60)
            ),
            features: event.planning.features
        )
    }

    var symbolName: String {
        guard eventType == .custom,
              let symbol = customEventType?.symbolName,
              CustomEventTypeDefinition.allowedSymbolNames.contains(symbol) else {
            return eventType.symbolName
        }
        return symbol
    }

    func typeName(for language: AppLanguage) -> String {
        guard eventType == .custom,
              let name = customEventType?.name.trimmingCharacters(
                  in: .whitespacesAndNewlines
              ), !name.isEmpty else {
            return eventType.displayName(for: language)
        }
        return name
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, defaultTitle, eventType, customEventType, location, memo
        case currency, expectedParticipantCount, durationMinutes, features
        case createdAt, updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        defaultTitle = try container.decodeIfPresent(
            String.self,
            forKey: .defaultTitle
        ) ?? ""
        eventType = try container.decodeIfPresent(
            EventType.self,
            forKey: .eventType
        ) ?? .other
        customEventType = try container.decodeIfPresent(
            EventCustomTypeSnapshot.self,
            forKey: .customEventType
        )
        if eventType != .custom { customEventType = nil }
        location = try container.decodeIfPresent(String.self, forKey: .location) ?? ""
        memo = try container.decodeIfPresent(String.self, forKey: .memo) ?? ""
        currency = try container.decodeIfPresent(
            AppCurrency.self,
            forKey: .currency
        ) ?? .jpy
        expectedParticipantCount = max(
            1,
            try container.decodeIfPresent(
                Int.self,
                forKey: .expectedParticipantCount
            ) ?? 1
        )
        durationMinutes = max(
            0,
            try container.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 120
        )
        features = try container.decodeIfPresent(
            EventFeatureConfiguration.self,
            forKey: .features
        ) ?? eventType.defaultFeatures
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
            ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
            ?? createdAt
    }
}
