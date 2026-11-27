import SwiftUI

struct EventOverviewView: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @EnvironmentObject private var profileStore: ProfileStore
    @ObservedObject private var lifecycleStore = EventLifecycleStore.shared

    @State private var selectedYear: Int
    @State private var convertedAmounts: [UUID: Int] = [:]
    @State private var conversionFailures: Set<UUID> = []
    @State private var isConverting = false

    private var language: AppLanguage { profileStore.activeLanguage }
    private var referenceCurrency: AppCurrency {
        profileStore.activeReferenceCurrency
    }
    private var availableYears: [Int] {
        EventAnnualSummary.availableYears(from: viewModel.events)
    }
    private var summary: EventAnnualSummary {
        EventAnnualSummary(year: selectedYear, events: viewModel.events)
    }
    private var sortedEvents: [Event] {
        summary.events.sorted {
            $0.date == $1.date
                ? $0.displayTitle(for: language).localizedStandardCompare(
                    $1.displayTitle(for: language)
                ) == .orderedAscending
                : $0.date > $1.date
        }
    }
    private var hasExpenses: Bool {
        summary.eventsWithExpensesCount > 0
    }
    private var needsConversion: Bool {
        summary.expenseTotals.keys.contains { $0 != referenceCurrency }
    }
    private var convertedTotal: Int {
        convertedAmounts.values.reduce(0, +)
    }
    private var conversionKey: String {
        let values = summary.events
            .sorted { $0.id.uuidString < $1.id.uuidString }
            .map {
                "\($0.id.uuidString):\($0.currency.code):\($0.totalExpenseAmount)"
            }
            .joined(separator: "|")
        return "\(selectedYear):\(referenceCurrency.code):\(values)"
    }

    init(calendar: Calendar = .current, now: Date = Date()) {
        _selectedYear = State(
            initialValue: calendar.component(.year, from: now)
        )
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                headerCard
                yearPicker

                if summary.events.isEmpty {
                    emptyCard
                } else {
                    metricsGrid
                    conversionNotice
                    eventList
                }
            }
            .padding()
            .padding(.bottom, 30)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(
            t(
                "イベント横断確認", "Event Overview", "活动总览", "活動總覽",
                "이벤트 전체 보기", "Resumen de eventos", "Visão geral dos eventos"
            )
        )
        .navigationBarTitleDisplayMode(.inline)
        .task(id: conversionKey) {
            await loadConvertedAmounts()
        }
        .onChange(of: availableYears) {
            if !availableYears.contains(selectedYear) {
                selectedYear = availableYears.first ?? selectedYear
            }
        }
        .tint(AppTheme.primary)
    }

    private var headerCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "calendar.badge.checkmark")
                .font(.system(size: 24, weight: .semibold))
                .frame(width: 54, height: 54)
                .background(.white.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 17))

            VStack(alignment: .leading, spacing: 4) {
                Text(
                    t(
                        "1年分をまとめて確認", "Review a Year at a Glance",
                        "汇总查看全年", "一次查看全年", "한 해를 한눈에 확인",
                        "Revisa un año de un vistazo", "Veja o ano de uma só vez"
                    )
                )
                .font(.headline)

                Text(
                    t(
                        "進行中とアーカイブ済みを一緒に集計します。",
                        "Active and archived events are counted together.",
                        "同时统计进行中和已归档的活动。",
                        "同時計算進行中與已封存的活動。",
                        "진행 중 및 보관된 이벤트를 함께 집계합니다.",
                        "Cuenta juntos los eventos activos y archivados.",
                        "Conta eventos ativos e arquivados juntos."
                    )
                )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.82))
            }

            Spacer()
        }
        .foregroundStyle(.white)
        .padding(18)
        .background(AppTheme.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var yearPicker: some View {
        HStack {
            Label(
                t("集計年", "Year", "统计年份", "統計年份", "집계 연도", "Año", "Ano"),
                systemImage: "calendar"
            )
            .font(.headline)

            Spacer()

            Picker("", selection: $selectedYear) {
                ForEach(availableYears, id: \.self) { year in
                    Text(yearText(year)).tag(year)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
        }
        .appCard()
    }

    private var metricsGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible()), count: 2),
            spacing: 12
        ) {
            metricCard(
                title: t("イベント", "Events", "活动", "活動", "이벤트", "Eventos", "Eventos"),
                value: countText(summary.eventCount),
                symbol: "calendar"
            )
            metricCard(
                title: t("延べ参加枠", "Participant Slots", "累计参与人数", "累計參與人數", "누적 참가 인원", "Participaciones", "Participações"),
                value: participantText(summary.participantCount),
                symbol: "person.2.fill"
            )
            metricCard(
                title: t("記録費用", "Recorded Expenses", "已记录费用", "已記錄費用", "기록된 비용", "Gastos registrados", "Despesas registradas"),
                value: expenseTotalText,
                symbol: "banknote.fill"
            )
            metricCard(
                title: t("精算完了", "Settled", "结算完成", "結算完成", "정산 완료", "Liquidados", "Acertados"),
                value: "\(summary.settledEventCount)/\(summary.eventsWithExpensesCount)",
                symbol: "checkmark.circle.fill"
            )
        }
    }

    private func metricCard(
        title: String,
        value: String,
        symbol: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 34, height: 34)
                .background(AppTheme.primary.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Text(value)
                .font(.title3.bold().monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .appCard()
    }

    @ViewBuilder
    private var conversionNotice: some View {
        if isConverting && hasExpenses {
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text(
                    t(
                        "参考換算額を計算しています", "Calculating the reference amount",
                        "正在计算参考换算金额", "正在計算參考換算金額",
                        "참고 환산 금액을 계산 중입니다", "Calculando el importe de referencia",
                        "Calculando o valor de referência"
                    )
                )
                .font(.caption)
                Spacer()
            }
            .appCard()
        } else if !conversionFailures.isEmpty {
            Label(
                t(
                    "一部の通貨を換算できなかったため、合計を表示できません。各イベントの現地金額を確認してください。",
                    "Some currencies could not be converted, so the total is unavailable. Check each event's local amount.",
                    "部分货币无法换算，因此无法显示合计。请查看各活动的当地金额。",
                    "部分貨幣無法換算，因此無法顯示合計。請查看各活動的當地金額。",
                    "일부 통화를 환산할 수 없어 합계를 표시할 수 없습니다. 각 이벤트의 현지 금액을 확인하세요.",
                    "No se pudieron convertir algunas monedas. Revisa el importe local de cada evento.",
                    "Não foi possível converter algumas moedas. Confira o valor local de cada evento."
                ),
                systemImage: "exclamationmark.triangle.fill"
            )
            .font(.caption)
            .foregroundStyle(AppTheme.warning)
            .appCard()
        } else if needsConversion && hasExpenses {
            VStack(alignment: .leading, spacing: 6) {
                Label(
                    t(
                        "参考換算額は目安です", "Reference Conversion Is an Estimate",
                        "参考换算金额仅供参考", "參考換算金額僅供參考",
                        "참고 환산 금액은 예상치입니다", "La conversión es orientativa",
                        "A conversão é uma estimativa"
                    ),
                    systemImage: "info.circle.fill"
                )
                Text(
                    t(
                        "イベントの記録通貨は変更せず、設定した参考換算先で合計しています。",
                        "Original event currencies stay unchanged; the total uses your reference currency.",
                        "不会更改活动记录货币，仅按设置的参考货币合计。",
                        "不會變更活動記錄貨幣，僅依設定的參考貨幣合計。",
                        "이벤트 기록 통화는 바꾸지 않고 설정한 참고 통화로 합산합니다.",
                        "No cambia la moneda original; el total usa tu moneda de referencia.",
                        "A moeda original não muda; o total usa sua moeda de referência."
                    )
                )
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .appCard()
        }
    }

    private var eventList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(
                    t(
                        "対象イベント", "Events in This Year", "本年度活动",
                        "本年度活動", "해당 연도 이벤트", "Eventos del año",
                        "Eventos do ano"
                    )
                )
                .font(.title3.bold())

                Spacer()
                Text(countText(summary.eventCount))
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }

            ForEach(sortedEvents) { event in
                NavigationLink {
                    EventDetailView(eventId: event.id)
                        .environmentObject(viewModel)
                        .environmentObject(profileStore)
                } label: {
                    eventRow(event)
                }
                .buttonStyle(.plain)
            }

            if needsConversion {
                Link(destination: URL(string: "https://www.exchangerate-api.com")!) {
                    HStack(spacing: 4) {
                        Text("Rates By Exchange Rate API")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func eventRow(_ event: Event) -> some View {
        let isArchived = lifecycleStore.isArchived(event.id)

        return HStack(spacing: 12) {
            Image(systemName: event.eventTypeSymbolName)
                .font(.headline)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 42, height: 42)
                .background(AppTheme.primary.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(event.displayTitle(for: language))
                        .font(.subheadline.bold())
                        .lineLimit(1)

                    if isArchived {
                        Image(systemName: "archivebox.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(event.scheduleText(for: language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 10) {
                    Label(
                        participantText(event.calculationParticipantCount),
                        systemImage: "person.2.fill"
                    )
                    Label(
                        event.settlementStatusText(for: language),
                        systemImage: settlementSymbol(event)
                    )
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(event.currency.formatted(minorUnits: event.totalExpenseAmount))
                    .font(.caption.bold().monospacedDigit())
                    .foregroundStyle(AppTheme.success)

                if event.currency != referenceCurrency,
                   let amount = convertedAmounts[event.id] {
                    Text("≈ \(referenceCurrency.formatted(minorUnits: amount))")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .appCard()
    }

    private var emptyCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 34))
                .foregroundStyle(AppTheme.primary)
            Text(
                t(
                    "この年のイベントはありません", "No Events in This Year",
                    "本年度没有活动", "本年度沒有活動", "이 연도에는 이벤트가 없습니다",
                    "No hay eventos en este año", "Não há eventos neste ano"
                )
            )
            .font(.headline)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .appCard()
    }

    private var expenseTotalText: String {
        guard hasExpenses else {
            return referenceCurrency.formatted(minorUnits: 0)
        }
        guard !isConverting, conversionFailures.isEmpty else { return "—" }
        return (needsConversion ? "≈ " : "")
            + referenceCurrency.formatted(minorUnits: convertedTotal)
    }

    private func settlementSymbol(_ event: Event) -> String {
        if event.transfers.isEmpty { return "clock.fill" }
        return event.transfers.allSatisfy(\.isPaid)
            ? "checkmark.circle.fill"
            : "arrow.triangle.2.circlepath"
    }

    @MainActor
    private func loadConvertedAmounts() async {
        isConverting = true
        convertedAmounts = [:]
        conversionFailures = []

        var values: [UUID: Int] = [:]
        var failures: Set<UUID> = []

        for event in summary.events where event.totalExpenseAmount != 0 {
            do {
                let amount = try await ExchangeRateService.shared.convert(
                    minorUnits: event.totalExpenseAmount,
                    from: event.currency,
                    to: referenceCurrency
                )
                try Task.checkCancellation()
                values[event.id] = amount
            } catch is CancellationError {
                return
            } catch {
                failures.insert(event.id)
            }
        }

        convertedAmounts = values
        conversionFailures = failures
        isConverting = false
    }

    private func yearText(_ year: Int) -> String {
        t(
            "\(year)年", "\(year)", "\(year)年", "\(year)年", "\(year)년",
            "\(year)", "\(year)"
        )
    }

    private func countText(_ count: Int) -> String {
        t(
            "\(count)件", "\(count)", "\(count)个", "\(count)個", "\(count)개",
            "\(count)", "\(count)"
        )
    }

    private func participantText(_ count: Int) -> String {
        "\(count) \(language.participantUnit(for: count))"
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

#Preview {
    NavigationStack {
        EventOverviewView()
            .environmentObject(EventViewModel())
            .environmentObject(ProfileStore())
    }
}
