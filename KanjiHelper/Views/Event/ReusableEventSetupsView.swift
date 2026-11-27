import SwiftUI

struct ReusableEventSetupsView: View {
    @EnvironmentObject private var profileStore: ProfileStore

    private var language: AppLanguage { profileStore.activeLanguage }
    private var groups: [SavedParticipantGroup] {
        profileStore.activeParticipantGroups
    }
    private var templates: [EventTemplateDefinition] {
        profileStore.activeEventTemplates
    }

    var body: some View {
        List {
            Section {
                if groups.isEmpty {
                    emptyRow(
                        t(
                            "固定グループはありません", "No Saved Groups",
                            "暂无固定群组", "尚無固定群組", "저장된 그룹이 없습니다",
                            "No hay grupos guardados", "Não há grupos salvos"
                        ),
                        symbol: "person.3.fill"
                    )
                } else {
                    ForEach(groups) { group in
                        NavigationLink {
                            SavedParticipantGroupEditor(group: group)
                        } label: {
                            setupRow(
                                group.name,
                                detail: memberCountText(group.members.count),
                                symbol: group.symbolName
                            )
                        }
                    }
                    .onDelete(perform: deleteGroups)
                }
            } header: {
                Text(
                    t(
                        "固定グループ", "Saved Groups", "固定群组", "固定群組",
                        "저장된 그룹", "Grupos guardados", "Grupos salvos"
                    )
                )
            } footer: {
                Text(
                    t(
                        "よく集まるメンバーを、新しいイベントへまとめて追加できます。",
                        "Add frequent members to a new event in one step.",
                        "可将常用成员一次添加到新活动。",
                        "可將常用成員一次加入新活動。",
                        "자주 모이는 멤버를 새 이벤트에 한 번에 추가할 수 있습니다.",
                        "Añade miembros frecuentes a un evento de una vez.",
                        "Adicione membros frequentes a um evento de uma vez."
                    )
                )
            }

            Section {
                if templates.isEmpty {
                    emptyRow(
                        t(
                            "テンプレートはありません", "No Event Templates",
                            "暂无活动模板", "尚無活動範本", "이벤트 템플릿이 없습니다",
                            "No hay plantillas", "Não há modelos"
                        ),
                        symbol: "square.on.square"
                    )
                } else {
                    ForEach(templates) { template in
                        NavigationLink {
                            EventTemplateEditor(
                                template: template,
                                defaultCurrency: profileStore.activeHomeCurrency
                            )
                        } label: {
                            setupRow(
                                template.name,
                                detail: template.typeName(for: language),
                                symbol: template.symbolName
                            )
                        }
                    }
                    .onDelete(perform: deleteTemplates)
                }
            } header: {
                Text(
                    t(
                        "イベントテンプレート", "Event Templates", "活动模板",
                        "活動範本", "이벤트 템플릿", "Plantillas de evento",
                        "Modelos de evento"
                    )
                )
            } footer: {
                Text(
                    t(
                        "種類・機能・通貨・場所・メモ・所要時間を再利用します。費用や支払い状況は保存しません。",
                        "Reuse the type, features, currency, place, notes, and duration. Expenses and payment status are never saved.",
                        "重复使用类型、功能、货币、地点、备注和时长，不保存费用或付款状态。",
                        "重複使用類型、功能、貨幣、地點、備註與時長，不儲存費用或付款狀態。",
                        "유형, 기능, 통화, 장소, 메모와 소요 시간을 재사용합니다. 비용과 결제 상태는 저장하지 않습니다.",
                        "Reutiliza tipo, funciones, moneda, lugar, notas y duración; no guarda gastos ni pagos.",
                        "Reutiliza tipo, recursos, moeda, local, notas e duração; não salva despesas nem pagamentos."
                    )
                )
            }
        }
        .navigationTitle(
            t(
                "再利用設定", "Reusable Setups", "可复用设置", "可重複使用設定",
                "재사용 설정", "Configuraciones reutilizables", "Configurações reutilizáveis"
            )
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    NavigationLink {
                        SavedParticipantGroupEditor(group: nil)
                    } label: {
                        Label(
                            t(
                                "固定グループを追加", "Add Saved Group", "添加固定群组",
                                "新增固定群組", "저장 그룹 추가", "Añadir grupo",
                                "Adicionar grupo"
                            ),
                            systemImage: "person.3.fill"
                        )
                    }

                    NavigationLink {
                        EventTemplateEditor(
                            template: nil,
                            defaultCurrency: profileStore.activeHomeCurrency
                        )
                    } label: {
                        Label(
                            t(
                                "テンプレートを追加", "Add Template", "添加模板",
                                "新增範本", "템플릿 추가", "Añadir plantilla",
                                "Adicionar modelo"
                            ),
                            systemImage: "square.on.square"
                        )
                    }
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }

    private func setupRow(_ title: String, detail: String, symbol: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium))
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 30)
        }
    }

    private func emptyRow(_ title: String, symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    private func memberCountText(_ count: Int) -> String {
        t(
            "(count)人", "(count) members", "(count)人", "(count)人",
            "(count)명", "(count) miembros", "(count) membros"
        )
    }

    private func deleteGroups(at offsets: IndexSet) {
        let ids = offsets.compactMap {
            groups.indices.contains($0) ? groups[$0].id : nil
        }
        ids.forEach { profileStore.deleteParticipantGroup(id: $0) }
    }

    private func deleteTemplates(at offsets: IndexSet) {
        let ids = offsets.compactMap {
            templates.indices.contains($0) ? templates[$0].id : nil
        }
        ids.forEach { profileStore.deleteEventTemplate(id: $0) }
    }

    private func t(
        _ ja: String, _ en: String, _ zhHans: String, _ zhHant: String,
        _ ko: String, _ es: String, _ pt: String
    ) -> String {
        language.text(
            ja: ja, en: en, zhHans: zhHans, zhHant: zhHant,
            ko: ko, es: es, pt: pt
        )
    }
}

struct SavedParticipantGroupEditor: View {
    @EnvironmentObject private var profileStore: ProfileStore
    @Environment(\.dismiss) private var dismiss

    private let id: UUID
    private let createdAt: Date

    @State private var name: String
    @State private var symbolName: String
    @State private var members: [SavedGroupMember]

    private var language: AppLanguage { profileStore.activeLanguage }
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var namedMembers: [SavedGroupMember] {
        members.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    private let columns = Array(repeating: GridItem(.flexible()), count: 4)

    init(group: SavedParticipantGroup?) {
        id = group?.id ?? UUID()
        createdAt = group?.createdAt ?? Date()
        _name = State(initialValue: group?.name ?? "")
        _symbolName = State(initialValue: group?.symbolName ?? "person.3.fill")
        _members = State(initialValue: group?.members ?? [SavedGroupMember()])
    }

    var body: some View {
        Form {
            Section(
                t(
                    "基本情報", "Basics", "基本信息", "基本資訊", "기본 정보",
                    "Información básica", "Informações básicas"
                )
            ) {
                TextField(
                    t(
                        "グループ名", "Group Name", "群组名称", "群組名稱",
                        "그룹 이름", "Nombre del grupo", "Nome do grupo"
                    ),
                    text: $name
                )
            }

            Section(
                t("アイコン", "Icon", "图标", "圖示", "아이콘", "Icono", "Ícone")
            ) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(SavedParticipantGroup.allowedSymbolNames, id: \.self) { symbol in
                        Button {
                            symbolName = symbol
                        } label: {
                            Image(systemName: symbol)
                                .font(.title2)
                                .foregroundStyle(
                                    symbolName == symbol ? .white : AppTheme.primary
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(
                                    symbolName == symbol
                                        ? AppTheme.primary
                                        : AppTheme.primary.opacity(0.1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            Section {
                ForEach($members) { $member in
                    TextField(
                        t(
                            "メンバー名", "Member Name", "成员姓名", "成員姓名",
                            "멤버 이름", "Nombre", "Nome"
                        ),
                        text: $member.name
                    )
                }
                .onDelete { members.remove(atOffsets: $0) }

                Button {
                    members.append(SavedGroupMember())
                } label: {
                    Label(
                        t(
                            "メンバーを追加", "Add Member", "添加成员", "新增成員",
                            "멤버 추가", "Añadir miembro", "Adicionar membro"
                        ),
                        systemImage: "plus.circle.fill"
                    )
                }
            } header: {
                Text(
                    t(
                        "メンバー", "Members", "成员", "成員", "멤버",
                        "Miembros", "Membros"
                    )
                )
            }
        }
        .navigationTitle(
            t(
                "固定グループ", "Saved Group", "固定群组", "固定群組", "저장된 그룹",
                "Grupo guardado", "Grupo salvo"
            )
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(
                    t("保存", "Save", "保存", "儲存", "저장", "Guardar", "Salvar"),
                    action: save
                )
                .disabled(trimmedName.isEmpty || namedMembers.isEmpty)
            }
        }
    }

    private func save() {
        let group = SavedParticipantGroup(
            id: id,
            name: trimmedName,
            symbolName: symbolName,
            members: namedMembers,
            createdAt: createdAt
        )
        if profileStore.saveParticipantGroup(group) { dismiss() }
    }

    private func t(
        _ ja: String, _ en: String, _ zhHans: String, _ zhHant: String,
        _ ko: String, _ es: String, _ pt: String
    ) -> String {
        language.text(
            ja: ja, en: en, zhHans: zhHans, zhHant: zhHant,
            ko: ko, es: es, pt: pt
        )
    }
}

struct EventTemplateEditor: View {
    @EnvironmentObject private var profileStore: ProfileStore
    @Environment(\.dismiss) private var dismiss

    private let id: UUID
    private let createdAt: Date
    private let embeddedCustomEventType: EventCustomTypeSnapshot?

    @State private var name: String
    @State private var defaultTitle: String
    @State private var eventType: EventType
    @State private var customEventTypeId: UUID?
    @State private var location: String
    @State private var memo: String
    @State private var currency: AppCurrency
    @State private var expectedParticipantCount: Int
    @State private var durationMinutes: Int
    @State private var enabledFeatures: Set<EventFeature>

    private var language: AppLanguage { profileStore.activeLanguage }
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var availableCustomEventTypes: [CustomEventTypeDefinition] {
        var definitions = profileStore.activeCustomEventTypes
        if let snapshot = embeddedCustomEventType {
            definitions.removeAll { $0.id == snapshot.id }
            definitions.insert(
                CustomEventTypeDefinition(
                    id: snapshot.id,
                    name: snapshot.name,
                    symbolName: snapshot.symbolName,
                    features: EventFeatureConfiguration(enabled: enabledFeatures),
                    createdAt: .distantPast,
                    updatedAt: .distantPast
                ),
                at: 0
            )
        }
        return definitions
    }
    private var selectedCustomEventType: CustomEventTypeDefinition? {
        availableCustomEventTypes.first { $0.id == customEventTypeId }
    }
    private var canSave: Bool {
        !trimmedName.isEmpty && (eventType != .custom || selectedCustomEventType != nil)
    }

    init(template: EventTemplateDefinition?, defaultCurrency: AppCurrency) {
        id = template?.id ?? UUID()
        createdAt = template?.createdAt ?? Date()
        embeddedCustomEventType = template?.customEventType
        let initialType = template?.eventType ?? .other
        _name = State(initialValue: template?.name ?? "")
        _defaultTitle = State(initialValue: template?.defaultTitle ?? "")
        _eventType = State(initialValue: initialType)
        _customEventTypeId = State(initialValue: template?.customEventType?.id)
        _location = State(initialValue: template?.location ?? "")
        _memo = State(initialValue: template?.memo ?? "")
        _currency = State(initialValue: template?.currency ?? defaultCurrency)
        _expectedParticipantCount = State(
            initialValue: template?.expectedParticipantCount ?? 1
        )
        _durationMinutes = State(initialValue: template?.durationMinutes ?? 120)
        _enabledFeatures = State(
            initialValue: template?.features.enabled
                ?? initialType.defaultFeatures.enabled
        )
    }

    var body: some View {
        Form {
            Section(
                t(
                    "テンプレート", "Template", "模板", "範本", "템플릿",
                    "Plantilla", "Modelo"
                )
            ) {
                TextField(
                    t(
                        "テンプレート名", "Template Name", "模板名称", "範本名稱",
                        "템플릿 이름", "Nombre de la plantilla", "Nome do modelo"
                    ),
                    text: $name
                )
                TextField(
                    t(
                        "初期イベント名（任意）", "Default Event Name (Optional)",
                        "默认活动名称（可选）", "預設活動名稱（選填）",
                        "기본 이벤트 이름(선택)", "Nombre inicial (opcional)",
                        "Nome inicial (opcional)"
                    ),
                    text: $defaultTitle
                )
            }

            Section(
                t(
                    "イベント設定", "Event Settings", "活动设置", "活動設定",
                    "이벤트 설정", "Configuración", "Configurações"
                )
            ) {
                Picker(
                    t("種類", "Type", "类型", "類型", "유형", "Tipo", "Tipo"),
                    selection: $eventType
                ) {
                    ForEach(EventType.allCases) { type in
                        Label(
                            type.displayName(for: language),
                            systemImage: type.symbolName
                        )
                        .tag(type)
                    }
                }

                if eventType == .custom {
                    Picker(
                        t(
                            "カスタム種類", "Custom Type", "自定义类型", "自訂類型",
                            "사용자 설정 유형", "Tipo personalizado", "Tipo personalizado"
                        ),
                        selection: $customEventTypeId
                    ) {
                        Text("—").tag(UUID?.none)
                        ForEach(availableCustomEventTypes) { definition in
                            Text(definition.name).tag(Optional(definition.id))
                        }
                    }
                }

                Picker(
                    t("通貨", "Currency", "货币", "貨幣", "통화", "Moneda", "Moeda"),
                    selection: $currency
                ) {
                    ForEach(AppCurrency.allCases) { item in
                        Text(item.pickerTitle(for: language)).tag(item)
                    }
                }

                Stepper(value: $expectedParticipantCount, in: 1...999) {
                    LabeledContent(
                        t(
                            "予定人数", "Expected Guests", "预计人数", "預計人數",
                            "예상 인원", "Personas previstas", "Pessoas previstas"
                        ),
                        value: "\(expectedParticipantCount)"
                    )
                }

                Stepper(
                    value: $durationMinutes,
                    in: 0...(60 * 24 * 30),
                    step: 30
                ) {
                    LabeledContent(
                        t(
                            "所要時間", "Duration", "时长", "時長", "소요 시간",
                            "Duración", "Duração"
                        ),
                        value: durationText
                    )
                }

                TextField(
                    t("場所（任意）", "Place (Optional)", "地点（可选）", "地點（選填）", "장소(선택)", "Lugar (opcional)", "Local (opcional)"),
                    text: $location
                )

                TextField(
                    t("メモ（任意）", "Notes (Optional)", "备注（可选）", "備註（選填）", "메모(선택)", "Notas (opcional)", "Notas (opcional)"),
                    text: $memo,
                    axis: .vertical
                )
                .lineLimit(2...5)
            }

            Section {
                NavigationLink {
                    EventFeatureSettingsView(
                        enabledFeatures: $enabledFeatures,
                        eventType: eventType,
                        language: language
                    )
                } label: {
                    LabeledContent(
                        t(
                            "使用する機能", "Event Features", "活动功能", "活動功能",
                            "이벤트 기능", "Funciones", "Recursos"
                        ),
                        value: "\(enabledFeatures.intersection(Set(EventFeature.allKnown)).count)"
                    )
                }
            }
        }
        .navigationTitle(
            t(
                "イベントテンプレート", "Event Template", "活动模板", "活動範本",
                "이벤트 템플릿", "Plantilla de evento", "Modelo de evento"
            )
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(
                    t("保存", "Save", "保存", "儲存", "저장", "Guardar", "Salvar"),
                    action: save
                )
                .disabled(!canSave)
            }
        }
        .onChange(of: eventType) { oldValue, newValue in
            guard oldValue != newValue else { return }
            if newValue == .custom {
                customEventTypeId = availableCustomEventTypes.first?.id
                enabledFeatures = selectedCustomEventType?.features.enabled
                    ?? newValue.defaultFeatures.enabled
            } else {
                customEventTypeId = nil
                enabledFeatures = newValue.defaultFeatures.enabled
            }
        }
        .onChange(of: customEventTypeId) { oldValue, newValue in
            guard oldValue != newValue, eventType == .custom,
                  let definition = selectedCustomEventType else { return }
            enabledFeatures = definition.features.enabled
        }
    }

    private var durationText: String {
        let days = durationMinutes / (60 * 24)
        let hours = durationMinutes % (60 * 24) / 60
        let minutes = durationMinutes % 60
        let values = [
            days > 0 ? "\(days)d" : nil,
            hours > 0 ? "\(hours)h" : nil,
            minutes > 0 ? "\(minutes)m" : nil
        ].compactMap { $0 }
        return values.isEmpty ? "0m" : values.joined(separator: " ")
    }

    private func save() {
        let template = EventTemplateDefinition(
            id: id,
            name: trimmedName,
            defaultTitle: defaultTitle,
            eventType: eventType,
            customEventType: selectedCustomEventType?.snapshot,
            location: location,
            memo: memo,
            currency: currency,
            expectedParticipantCount: expectedParticipantCount,
            durationMinutes: durationMinutes,
            features: EventFeatureConfiguration(enabled: enabledFeatures),
            createdAt: createdAt
        )
        if profileStore.saveEventTemplate(template) { dismiss() }
    }

    private func t(
        _ ja: String, _ en: String, _ zhHans: String, _ zhHant: String,
        _ ko: String, _ es: String, _ pt: String
    ) -> String {
        language.text(
            ja: ja, en: en, zhHans: zhHans, zhHant: zhHant,
            ko: ko, es: es, pt: pt
        )
    }
}

enum EventSetupSaveKind: String, Identifiable {
    case template
    case participantGroup

    var id: String { rawValue }
}

struct SaveEventSetupView: View {
    @EnvironmentObject private var profileStore: ProfileStore
    @Environment(\.dismiss) private var dismiss

    let event: Event
    let kind: EventSetupSaveKind

    @State private var name = ""

    private var language: AppLanguage { profileStore.activeLanguage }
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var memberNames: [String] {
        event.participants.compactMap {
            let value = $0.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return value.isEmpty ? nil : value
        }
    }
    private var canSave: Bool {
        !trimmedName.isEmpty && (kind == .template || !memberNames.isEmpty)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(namePrompt, text: $name)
                } footer: {
                    Text(detailText)
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(
                        t(
                            "キャンセル", "Cancel", "取消", "取消", "취소",
                            "Cancelar", "Cancelar"
                        )
                    ) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(
                        t("保存", "Save", "保存", "儲存", "저장", "Guardar", "Salvar"),
                        action: save
                    )
                    .disabled(!canSave)
                }
            }
            .onAppear {
                guard name.isEmpty else { return }
                name = event.displayTitle(for: language)
            }
        }
        .tint(AppTheme.primary)
    }

    private var navigationTitle: String {
        switch kind {
        case .template:
            return t(
                "テンプレートとして保存", "Save as Template", "保存为模板",
                "儲存為範本", "템플릿으로 저장", "Guardar como plantilla",
                "Salvar como modelo"
            )
        case .participantGroup:
            return t(
                "固定グループとして保存", "Save as Group", "保存为固定群组",
                "儲存為固定群組", "그룹으로 저장", "Guardar como grupo",
                "Salvar como grupo"
            )
        }
    }

    private var namePrompt: String {
        kind == .template
            ? t(
                "テンプレート名", "Template Name", "模板名称", "範本名稱",
                "템플릿 이름", "Nombre de la plantilla", "Nome do modelo"
            )
            : t(
                "グループ名", "Group Name", "群组名称", "群組名稱", "그룹 이름",
                "Nombre del grupo", "Nome do grupo"
            )
    }

    private var detailText: String {
        switch kind {
        case .template:
            return t(
                "種類・機能・通貨・場所・メモ・所要時間だけを保存します。費用・レシート・支払い状況は保存しません。",
                "Only the type, features, currency, place, notes, and duration are saved. Expenses, receipts, and payment status are excluded.",
                "仅保存类型、功能、货币、地点、备注和时长，不保存费用、收据或付款状态。",
                "僅儲存類型、功能、貨幣、地點、備註與時長，不儲存費用、收據或付款狀態。",
                "유형, 기능, 통화, 장소, 메모와 소요 시간만 저장합니다. 비용, 영수증과 결제 상태는 제외됩니다.",
                "Solo guarda tipo, funciones, moneda, lugar, notas y duración; excluye gastos, recibos y pagos.",
                "Salva apenas tipo, recursos, moeda, local, notas e duração; exclui despesas, recibos e pagamentos."
            )
        case .participantGroup:
            return t(
                "名前が入力されている\(memberNames.count)人を保存します。",
                "Saves the \(memberNames.count) named members.",
                "保存\(memberNames.count)名已填写姓名的成员。",
                "儲存\(memberNames.count)名已填寫姓名的成員。",
                "이름이 입력된 \(memberNames.count)명을 저장합니다.",
                "Guarda \(memberNames.count) miembros con nombre.",
                "Salva \(memberNames.count) membros com nome."
            )
        }
    }

    private func save() {
        let succeeded: Bool
        switch kind {
        case .template:
            succeeded = profileStore.saveEventTemplate(
                EventTemplateDefinition(event: event, name: trimmedName)
            )
        case .participantGroup:
            let members = memberNames.map { SavedGroupMember(name: $0) }
            succeeded = profileStore.saveParticipantGroup(
                SavedParticipantGroup(
                    name: trimmedName,
                    symbolName: event.eventTypeSymbolName,
                    members: members
                )
            )
        }
        if succeeded { dismiss() }
    }

    private func t(
        _ ja: String, _ en: String, _ zhHans: String, _ zhHant: String,
        _ ko: String, _ es: String, _ pt: String
    ) -> String {
        language.text(
            ja: ja, en: en, zhHans: zhHans, zhHant: zhHant,
            ko: ko, es: es, pt: pt
        )
    }
}
