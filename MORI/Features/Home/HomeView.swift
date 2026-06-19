import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @Binding var showingCheckIn: Bool
    @Binding var checkInDate: Date
    @State private var selectedDate = Date.now
    @State private var showingCalendar = false

    private let calendar = Calendar.current

    private var weekDates: [Date] {
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start else {
            return [selectedDate]
        }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private var completedCount: Int {
        store.rituals.filter { $0.isCompleted(on: selectedDate) }.count
    }

    private var selectedEntry: MoodEntry? {
        store.entry(on: selectedDate)
    }

    private var selectedCompletion: Double {
        store.completion(on: selectedDate)
    }

    private var isSelectedDateToday: Bool {
        calendar.isDateInToday(selectedDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 28) {
                    weekStrip
                    checkInSection
                    ritualSection

                    if let note = selectedEntry?.note, !note.isEmpty {
                        noteSection(note)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(MoriTheme.background)
            .navigationTitle(
                isSelectedDateToday
                    ? "오늘"
                    : selectedDate.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).month().day())
            )
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCalendar = true
                        MoriHaptics.selection()
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedDate.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).month().day()))
                            Image(systemName: "chevron.down")
                                .font(.caption2.weight(.bold))
                        }
                        .font(.subheadline.weight(.semibold))
                    }
                    .accessibilityLabel("날짜 선택, 현재 \(selectedDate.formatted(.dateTime.month().day()))")
                }
            }
            .sheet(isPresented: $showingCalendar) {
                calendarSheet
                    .presentationDetents([.height(470)])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(weekDates, id: \.self) { date in
                let isToday = calendar.isDateInToday(date)
                let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                let isFuture = calendar.startOfDay(for: date) > calendar.startOfDay(for: .now)
                let hasEntry = store.entries.contains { calendar.isDate($0.date, inSameDayAs: date) }

                Button {
                    withAnimation(.easeOut(duration: 0.18)) {
                        selectedDate = date
                    }
                    MoriHaptics.selection()
                } label: {
                    VStack(spacing: 8) {
                        Text(date.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).weekday(.narrow)))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(MoriTheme.secondaryText)

                        Text(date.formatted(.dateTime.day()))
                            .font(.subheadline.weight(isSelected || isToday ? .bold : .medium))
                            .foregroundStyle(isSelected ? MoriTheme.onAccent : MoriTheme.primaryText)
                            .frame(width: 36, height: 36)
                            .background(isSelected ? MoriTheme.mint : Color.clear, in: Circle())
                            .overlay {
                                if isToday && !isSelected {
                                    Circle().stroke(MoriTheme.mint, lineWidth: 1.5)
                                }
                            }

                        Circle()
                            .fill(hasEntry ? MoriTheme.mint : Color.clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .opacity(isFuture ? 0.35 : 1)
                }
                .buttonStyle(.plain)
                .disabled(isFuture)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(date.formatted(.dateTime.month().day().weekday(.wide))), \(hasEntry ? "기록 있음" : "기록 없음")\(isSelected ? ", 선택됨" : "")")
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    @ViewBuilder
    private var checkInSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(
                isSelectedDateToday ? "오늘 상태" : "이 날의 상태",
                trailing: isSelectedDateToday && store.currentStreak > 0 ? "연속 \(store.currentStreak)일" : nil
            )

            if let entry = selectedEntry {
                HStack(spacing: 14) {
                    Image(systemName: entry.mood.symbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(MoriTheme.mint)
                        .frame(width: 48, height: 48)
                        .background(MoriTheme.mint.opacity(0.12), in: Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.mood.title)
                            .font(.headline)
                            .foregroundStyle(MoriTheme.primaryText)
                        Text("에너지 \(Int(entry.energy * 100)) · 마음의 여유 \(Int(entry.calm * 100))")
                            .font(.subheadline)
                            .foregroundStyle(MoriTheme.secondaryText)
                    }

                    Spacer(minLength: 8)

                    Button("수정") {
                        checkInDate = selectedDate
                        showingCheckIn = true
                        MoriHaptics.selection()
                    }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .tint(MoriTheme.mint)
                }
                .padding(16)
                .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                VStack(alignment: .leading, spacing: 15) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(MoriTheme.mint)
                            .frame(width: 42, height: 42)
                            .background(MoriTheme.mint.opacity(0.12), in: Circle())

                        VStack(alignment: .leading, spacing: 5) {
                            Text(isSelectedDateToday ? "지금 상태를 기록해 보세요" : "이 날의 상태를 기록해 보세요")
                                .font(.headline)
                                .foregroundStyle(MoriTheme.primaryText)
                            Text(isSelectedDateToday ? "기분과 에너지를 남기는 데 10초면 충분해요." : "지나간 날도 편하게 돌아보고 기록할 수 있어요.")
                                .font(.subheadline)
                                .foregroundStyle(MoriTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Button {
                        checkInDate = selectedDate
                        showingCheckIn = true
                        MoriHaptics.selection()
                    } label: {
                        Text(isSelectedDateToday ? "체크인 시작" : "기록 추가")
                            .foregroundStyle(MoriTheme.onAccent)
                            .frame(maxWidth: .infinity)
                    }
                    .font(.headline)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 12))
                    .tint(MoriTheme.mint)
                }
                .padding(16)
                .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }

    private var ritualSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(isSelectedDateToday ? "오늘의 루틴" : "이 날의 루틴", trailing: "\(completedCount)/\(store.rituals.count)")

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    ProgressView(value: selectedCompletion)
                        .tint(MoriTheme.mint)
                    Text("\(Int(selectedCompletion * 100))%")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(MoriTheme.secondaryText)
                        .monospacedDigit()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                Divider().padding(.leading, 16)

                ForEach(Array(store.rituals.enumerated()), id: \.element.id) { index, ritual in
                    ritualRow(ritual)
                    if index < store.rituals.count - 1 {
                        Divider().padding(.leading, 62)
                    }
                }
            }
            .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func ritualRow(_ ritual: Ritual) -> some View {
        let completed = ritual.isCompleted(on: selectedDate)

        return Button {
            store.toggle(ritual, on: selectedDate)
            completed ? MoriHaptics.selection() : MoriHaptics.success()
        } label: {
            HStack(spacing: 13) {
                Image(systemName: ritual.symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.ritual(ritual.accent))
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(ritual.title)
                        .font(.body)
                        .foregroundStyle(completed ? MoriTheme.secondaryText : MoriTheme.primaryText)
                    Text("\(ritual.durationMinutes)분")
                        .font(.caption)
                        .foregroundStyle(MoriTheme.secondaryText)
                }

                Spacer()

                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(completed ? MoriTheme.mint : MoriTheme.secondaryText.opacity(0.55))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(ritual.title), \(ritual.durationMinutes)분, \(completed ? "완료" : "미완료")")
    }

    private func noteSection(_ note: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(isSelectedDateToday ? "오늘의 메모" : "이 날의 메모")
            Text(note)
                .font(.body)
                .foregroundStyle(MoriTheme.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private var calendarSheet: some View {
        NavigationStack {
            DatePicker(
                "날짜",
                selection: $selectedDate,
                in: ...Date.now,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            .padding(.horizontal, 16)
            .environment(\.locale, Locale(identifier: "ko_KR"))
            .navigationTitle("날짜 선택")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("오늘") {
                        selectedDate = .now
                        MoriHaptics.selection()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") { showingCalendar = false }
                }
            }
        }
    }

    private func sectionTitle(_ title: String, trailing: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(MoriTheme.primaryText)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(MoriTheme.secondaryText)
            }
        }
    }
}
