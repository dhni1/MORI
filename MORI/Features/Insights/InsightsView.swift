import Charts
import SwiftUI

struct InsightsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedMetric: InsightMetric = .energy

    private var recentEntries: [MoodEntry] { store.entries(inLastDays: 7) }

    var body: some View {
        NavigationStack {
            Group {
                if recentEntries.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(alignment: .leading, spacing: 24) {
                            metricPicker
                            summarySection
                            chartSection
                            historySection
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                    }
                }
            }
            .background(MoriTheme.background)
            .navigationTitle("기록")
        }
    }

    private var metricPicker: some View {
        Picker("지표", selection: $selectedMetric) {
            ForEach(InsightMetric.allCases) { metric in
                Text(metric.title).tag(metric)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: selectedMetric) {
            MoriHaptics.selection()
        }
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("최근 7일")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(MoriTheme.secondaryText)

            HStack(alignment: .lastTextBaseline, spacing: 7) {
                Text("\(Int(averageValue * 100))")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(MoriTheme.primaryText)
                    .contentTransition(.numericText())
                Text("평균")
                    .font(.subheadline)
                    .foregroundStyle(MoriTheme.secondaryText)
                Spacer()
                Label(trendLabel, systemImage: trendSymbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(trendColor)
            }

            Divider()

            HStack {
                summaryItem(title: "기록", value: "\(recentEntries.count)일")
                Spacer()
                summaryItem(title: "가장 높은 날", value: bestDayLabel)
                Spacer()
                summaryItem(title: "연속 기록", value: "\(store.currentStreak)일")
            }
        }
        .padding(18)
        .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func summaryItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(MoriTheme.secondaryText)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(MoriTheme.primaryText)
        }
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text(selectedMetric.title)
                    .font(.headline)
                Spacer()
                Text("0–100")
                    .font(.caption)
                    .foregroundStyle(MoriTheme.secondaryText)
            }

            Chart(recentEntries) { entry in
                AreaMark(
                    x: .value("날짜", entry.date),
                    y: .value(selectedMetric.title, selectedMetric.value(for: entry))
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [selectedMetric.color.opacity(0.22), selectedMetric.color.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("날짜", entry.date),
                    y: .value(selectedMetric.title, selectedMetric.value(for: entry))
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(selectedMetric.color)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                PointMark(
                    x: .value("날짜", entry.date),
                    y: .value(selectedMetric.title, selectedMetric.value(for: entry))
                )
                .foregroundStyle(selectedMetric.color)
                .symbolSize(28)
            }
            .chartYScale(domain: 0...1)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 0.5, 1]) { value in
                    AxisGridLine().foregroundStyle(MoriTheme.hairline)
                    AxisValueLabel {
                        if let number = value.as(Double.self) {
                            Text("\(Int(number * 100))")
                        }
                    }
                    .foregroundStyle(MoriTheme.secondaryText)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) {
                    AxisValueLabel(format: .dateTime.locale(Locale(identifier: "ko_KR")).weekday(.narrow))
                        .foregroundStyle(MoriTheme.secondaryText)
                }
            }
            .frame(height: 220)
            .animation(.easeInOut(duration: 0.25), value: selectedMetric)
        }
        .padding(18)
        .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("최근 7일 \(selectedMetric.title) 차트, 평균 \(Int(averageValue * 100))")
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("최근 체크인")
                .font(.title3.weight(.bold))
                .foregroundStyle(MoriTheme.primaryText)

            VStack(spacing: 0) {
                ForEach(Array(recentEntries.reversed().enumerated()), id: \.element.id) { index, entry in
                    HStack(spacing: 13) {
                        Image(systemName: entry.mood.symbol)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(MoriTheme.mint)
                            .frame(width: 36, height: 36)
                            .background(MoriTheme.mint.opacity(0.1), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(entry.mood.title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(MoriTheme.primaryText)
                            Text(entry.date.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).month().day().weekday(.abbreviated)))
                                .font(.caption)
                                .foregroundStyle(MoriTheme.secondaryText)
                        }

                        Spacer()

                        Text("\(Int(selectedMetric.value(for: entry) * 100))")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(selectedMetric.color)
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    if index < recentEntries.count - 1 {
                        Divider().padding(.leading, 65)
                    }
                }
            }
            .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("아직 기록이 없어요", systemImage: "chart.line.uptrend.xyaxis")
        } description: {
            Text("오늘 탭에서 첫 체크인을 남기면\n주간 변화가 여기에 표시돼요.")
        }
    }

    private var averageValue: Double {
        guard !recentEntries.isEmpty else { return 0 }
        return recentEntries.map { selectedMetric.value(for: $0) }.reduce(0, +) / Double(recentEntries.count)
    }

    private var bestDayLabel: String {
        guard let best = recentEntries.max(by: { selectedMetric.value(for: $0) < selectedMetric.value(for: $1) }) else {
            return "–"
        }
        return best.date.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).weekday(.abbreviated))
    }

    private var change: Double {
        guard let first = recentEntries.first, let last = recentEntries.last else { return 0 }
        return selectedMetric.value(for: last) - selectedMetric.value(for: first)
    }

    private var trendLabel: String {
        if abs(change) < 0.05 { return "유지" }
        return change > 0 ? "+\(Int(change * 100))" : "\(Int(change * 100))"
    }

    private var trendSymbol: String {
        if abs(change) < 0.05 { return "arrow.right" }
        return change > 0 ? "arrow.up.right" : "arrow.down.right"
    }

    private var trendColor: Color {
        if abs(change) < 0.05 { return MoriTheme.secondaryText }
        return change > 0 ? MoriTheme.mint : MoriTheme.apricot
    }
}

private enum InsightMetric: String, CaseIterable, Identifiable {
    case energy
    case calm

    var id: String { rawValue }
    var title: String { self == .energy ? "에너지" : "마음의 여유" }
    var color: Color { self == .energy ? MoriTheme.apricot : MoriTheme.sky }

    func value(for entry: MoodEntry) -> Double {
        self == .energy ? entry.energy : entry.calm
    }
}
