import SwiftUI

struct EventCreateHero: View {
    let title: String
    let eventType: EventType
    let customEventType: CustomEventTypeDefinition?
    let date: Date
    let participantCount: Int
    let language: AppLanguage

    private var titleText: String {
        let value = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? Event.untitledName(for: language) : value
    }

    private var dateText: String {
        date.formatted(Date.FormatStyle().month(.defaultDigits).day(.defaultDigits).locale(Locale(identifier: language.localeIdentifier)))
    }

    private var typeName: String {
        customEventType?.name ?? eventType.displayName(for: language)
    }

    private var typeSymbol: String {
        customEventType?.symbolName ?? eventType.symbolName
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(systemName: typeSymbol)
                    .font(.system(size: 25, weight: .semibold))
                    .frame(width: 58, height: 58)
                    .background(.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                VStack(alignment: .leading, spacing: 5) {
                    Text(language.eventText(.event)).font(.caption.bold()).opacity(0.75)
                    Text(titleText).font(.title3.bold()).lineLimit(2).minimumScaleFactor(0.75)
                }

                Spacer()
            }

            HStack(spacing: 0) {
                stat(typeName, language.eventText(.type), typeSymbol)
                divider
                stat("\(participantCount) \(language.participantUnit(for: participantCount))", language.eventText(.participants), "person.2.fill")
                divider
                stat(dateText, language.eventText(.date), "calendar")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(AppTheme.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .shadow(color: AppTheme.primary.opacity(0.18), radius: 14, y: 7)
    }

    private var divider: some View {
        Rectangle().fill(.white.opacity(0.22)).frame(width: 1, height: 44)
    }

    private func stat(_ value: String, _ title: String, _ symbol: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: symbol).font(.caption)
            Text(value).font(.subheadline.bold()).lineLimit(2).minimumScaleFactor(0.5).multilineTextAlignment(.center)
            Text(title).font(.caption2).lineLimit(1).minimumScaleFactor(0.65).opacity(0.72)
        }
        .frame(maxWidth: .infinity)
    }
}

struct EventBasicInfoCard: View {
    @Binding var title: String
    @Binding var date: Date
    @Binding var location: String
    let language: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            EventSectionTitle(title: language.eventText(.basicInfo), symbol: "pencil.and.list.clipboard")

            VStack(spacing: 0) {
                EventInputRow(icon: "textformat", title: language.eventText(.eventName)) {
                    TextField(language.eventText(.optional), text: $title).multilineTextAlignment(.trailing)
                }

                Divider().padding(.leading, 44)

                EventInputRow(icon: "calendar", title: language.eventText(.dateTime)) {
                    DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        .labelsHidden()
                        .environment(\.locale, Locale(identifier: language.localeIdentifier))
                }

                Divider().padding(.leading, 44)

                EventInputRow(icon: "mappin.and.ellipse", title: language.eventText(.location)) {
                    TextField(language.eventText(.optional), text: $location).multilineTextAlignment(.trailing)
                }
            }
            .appCard()
        }
    }
}

struct EventTypePickerCard: View {
    @Binding var eventType: EventType
    @Binding var customEventTypeId: UUID?
    let customEventTypes: [CustomEventTypeDefinition]
    let language: AppLanguage

    private let columns = Array(repeating: GridItem(.flexible()), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                EventSectionTitle(title: language.eventText(.eventType), symbol: "square.grid.2x2.fill")
                Text(language.eventText(.chooseEventType)).font(.caption).foregroundStyle(.secondary)
            }

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(EventType.allCases) { type in typeButton(type) }
            }

            if eventType == .custom {
                Divider()

                if customEventTypes.isEmpty {
                    Label(
                        language.text(
                            ja: "先にカスタム種類を作成してください。",
                            en: "Create a custom type first.",
                            zhHans: "请先创建自定义类型。", zhHant: "請先建立自訂類型。",
                            ko: "먼저 사용자 설정 유형을 만드세요.",
                            es: "Crea primero un tipo personalizado.",
                            pt: "Crie primeiro um tipo personalizado."
                        ),
                        systemImage: "info.circle"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                } else {
                    ForEach(customEventTypes) { definition in
                        customTypeButton(definition)
                    }
                }

                NavigationLink {
                    CustomEventTypesView()
                } label: {
                    Label(
                        language.text(
                            ja: "カスタム種類を管理", en: "Manage Custom Types",
                            zhHans: "管理自定义类型", zhHant: "管理自訂類型",
                            ko: "사용자 설정 유형 관리", es: "Gestionar tipos personalizados",
                            pt: "Gerenciar tipos personalizados"
                        ),
                        systemImage: "slider.horizontal.3"
                    )
                    .font(.subheadline.bold())
                }
            }
        }
        .appCard()
        .onChange(of: customEventTypes) {
            guard eventType == .custom,
                  !customEventTypes.contains(where: { $0.id == customEventTypeId }) else {
                return
            }
            customEventTypeId = customEventTypes.first?.id
        }
    }

    private func typeButton(_ type: EventType) -> some View {
        let selected = eventType == type

        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                eventType = type
                customEventTypeId = type == .custom
                    ? customEventTypes.first?.id
                    : nil
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: type.symbolName)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 34, height: 34)
                    .background(selected ? AppTheme.primary.opacity(0.14) : Color.clear)
                    .clipShape(Circle())

                Text(type.displayName(for: language))
                    .font(.caption.bold())
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(selected ? AppTheme.primary : Color.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 86)
            .background(selected ? AppTheme.primary.opacity(0.08) : Color(uiColor: .tertiarySystemGroupedBackground))
            .overlay {
                RoundedRectangle(cornerRadius: 15).stroke(selected ? AppTheme.primary : Color.clear, lineWidth: 1.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        .buttonStyle(.plain)
    }

    private func customTypeButton(
        _ definition: CustomEventTypeDefinition
    ) -> some View {
        let selected = customEventTypeId == definition.id

        return Button {
            customEventTypeId = definition.id
        } label: {
            HStack(spacing: 12) {
                Image(systemName: definition.symbolName)
                    .foregroundStyle(selected ? .white : AppTheme.primary)
                    .frame(width: 38, height: 38)
                    .background(selected ? AppTheme.primary : AppTheme.primary.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 11))

                Text(definition.name)
                    .font(.subheadline.bold())

                Spacer()

                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.primary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct EventReusePickerCard: View {
    let templates: [EventTemplateDefinition]
    let groups: [SavedParticipantGroup]
    let selectedTemplateName: String?
    let selectedGroupName: String?
    let language: AppLanguage
    let applyTemplate: (EventTemplateDefinition) -> Void
    let applyGroup: (SavedParticipantGroup) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                EventSectionTitle(
                    title: t(
                        "保存済み設定を使う", "Use Saved Setup", "使用已保存设置",
                        "使用已儲存設定", "저장된 설정 사용", "Usar configuración guardada",
                        "Usar configuração salva"
                    ),
                    symbol: "arrow.triangle.2.circlepath"
                )
                Text(
                    t(
                        "テンプレートと固定グループは別々に選べます。",
                        "Templates and saved groups can be applied separately.",
                        "模板和固定群组可分别应用。",
                        "範本與固定群組可分別套用。",
                        "템플릿과 저장된 그룹을 따로 적용할 수 있습니다.",
                        "Las plantillas y los grupos se aplican por separado.",
                        "Modelos e grupos podem ser aplicados separadamente."
                    )
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Menu {
                if templates.isEmpty {
                    Text(
                        t(
                            "テンプレートはありません", "No Templates", "暂无模板",
                            "尚無範本", "템플릿이 없습니다", "No hay plantillas",
                            "Não há modelos"
                        )
                    )
                } else {
                    ForEach(templates) { template in
                        Button {
                            applyTemplate(template)
                        } label: {
                            Label(template.name, systemImage: template.symbolName)
                        }
                    }
                }
            } label: {
                selectionRow(
                    title: t(
                        "イベントテンプレート", "Event Template", "活动模板",
                        "活動範本", "이벤트 템플릿", "Plantilla de evento",
                        "Modelo de evento"
                    ),
                    value: selectedTemplateName,
                    symbol: "square.on.square"
                )
            }
            .disabled(templates.isEmpty)

            Menu {
                if groups.isEmpty {
                    Text(
                        t(
                            "固定グループはありません", "No Saved Groups", "暂无固定群组",
                            "尚無固定群組", "저장된 그룹이 없습니다", "No hay grupos",
                            "Não há grupos"
                        )
                    )
                } else {
                    ForEach(groups) { group in
                        Button {
                            applyGroup(group)
                        } label: {
                            Label(group.name, systemImage: group.symbolName)
                        }
                    }
                }
            } label: {
                selectionRow(
                    title: t(
                        "固定グループ", "Saved Group", "固定群组", "固定群組",
                        "저장된 그룹", "Grupo guardado", "Grupo salvo"
                    ),
                    value: selectedGroupName,
                    symbol: "person.3.fill"
                )
            }
            .disabled(groups.isEmpty)

            NavigationLink {
                ReusableEventSetupsView()
            } label: {
                Label(
                    t(
                        "再利用設定を管理", "Manage Saved Setups", "管理可复用设置",
                        "管理可重複使用設定", "재사용 설정 관리",
                        "Gestionar configuraciones", "Gerenciar configurações"
                    ),
                    systemImage: "gearshape.fill"
                )
                .font(.subheadline.bold())
            }
        }
        .appCard()
    }

    private func selectionRow(
        title: String,
        value: String?,
        symbol: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.bold())
                Text(
                    value ?? t(
                        "選択", "Choose", "选择", "選擇", "선택", "Elegir", "Escolher"
                    )
                )
                .font(.caption)
                .foregroundStyle(value == nil ? .secondary : AppTheme.primary)
            }

            Spacer()
            Image(systemName: "chevron.up.chevron.down")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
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

struct EventParticipantCountCard: View {
    @Binding var participantCount: Int
    let language: AppLanguage
    var minimumCount = 1

    private let quickAmounts = [2, 4, 6, 8, 10]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            EventSectionTitle(title: language.eventText(.participants), symbol: "person.2.fill")

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) { description; Spacer(); countView }

                VStack(alignment: .leading, spacing: 12) {
                    description
                    HStack { Spacer(); countView }
                }
            }

            HStack(spacing: 12) {
                stepButton(symbol: "minus", disabled: participantCount <= minimumCount) {
                    participantCount = max(minimumCount, participantCount - 1)
                }

                stepButton(symbol: "plus", disabled: participantCount >= 999) {
                    participantCount = min(999, participantCount + 1)
                }

                Spacer()
                Text(language.eventText(.oneAtATime)).font(.caption).foregroundStyle(.secondary)
            }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(quickAmounts, id: \.self) { quickButton($0, adding: false) }
                }

                HStack(spacing: 8) {
                    ForEach(quickAmounts, id: \.self) { quickButton($0, adding: true) }
                }
            }
        }
        .appCard()
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(language.eventText(.howManyPeople)).font(.subheadline.bold())

            Text(language.eventText(minimumCount > 1 ? .participantMinimum : .participantHelp))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var countView: some View {
        HStack(alignment: .lastTextBaseline, spacing: 4) {
            Text("\(participantCount)")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.primary)
                .monospacedDigit()

            Text(language.participantUnit(for: participantCount))
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
    }

    private func stepButton(symbol: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 48, height: 38)
                .background(Color(uiColor: .tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.35 : 1)
    }

    private func quickButton(_ amount: Int, adding: Bool) -> some View {
        let disabled = adding ? participantCount >= 999 : participantCount <= minimumCount
        let color = adding ? AppTheme.primary : AppTheme.danger

        return Button {
            participantCount = adding
                ? min(999, participantCount + amount)
                : max(minimumCount, participantCount - amount)
        } label: {
            Text("\(adding ? "+" : "-")\(amount)")
                .font(.caption.bold())
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(color.opacity(0.08))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.35 : 1)
    }
}

struct EventMemoCard: View {
    @Binding var memo: String
    let language: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                EventSectionTitle(title: language.eventText(.memo), symbol: "note.text")
                Text(language.eventText(.memoHelp)).font(.caption).foregroundStyle(.secondary)
            }

            TextField(language.eventText(.memoPlaceholder), text: $memo, axis: .vertical)
                .lineLimit(3...6)
                .inputStyle()
        }
        .appCard()
    }
}

struct EventSectionTitle: View {
    let title: String
    let symbol: String

    var body: some View {
        Label(title, systemImage: symbol)
            .font(.headline)
            .foregroundStyle(.primary)
            .labelStyle(EventSectionLabelStyle())
    }
}

private struct EventSectionLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon.foregroundStyle(AppTheme.primary)
            configuration.title
        }
    }
}

struct EventInputRow<Content: View>: View {
    let icon: String
    let title: String
    @ViewBuilder let content: Content

    init(icon: String, title: String, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.content = content()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { rowLabel; Spacer(minLength: 8); content }

            VStack(alignment: .leading, spacing: 10) {
                rowLabel
                content.frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding(.vertical, 10)
    }

    private var rowLabel: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption.bold())
                .foregroundStyle(AppTheme.primary)
                .frame(width: 32, height: 32)
                .background(AppTheme.primary.opacity(0.09))
                .clipShape(Circle())

            Text(title)
                .font(.subheadline.bold())
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
    }
}
