import SwiftUI

struct RitualsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showingAddRitual = false
    @State private var activeRitual: Ritual?

    private var completedCount: Int {
        store.rituals.filter { $0.isCompleted(on: .now) }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    progressSummary
                        .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                }

                Section("오늘") {
                    ForEach(store.rituals) { ritual in
                        ritualRow(ritual)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    guard let index = store.rituals.firstIndex(where: { $0.id == ritual.id }) else { return }
                                    store.removeRitual(at: IndexSet(integer: index))
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(MoriTheme.background)
            .navigationTitle("루틴")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddRitual = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("새 루틴 추가")
                }
            }
        }
        .sheet(isPresented: $showingAddRitual) {
            AddRitualView()
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $activeRitual) { ritual in
            RitualTimerView(ritual: ritual)
                .presentationDetents([.large])
        }
    }

    private var progressSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("오늘의 진행")
                    .font(.headline)
                    .foregroundStyle(MoriTheme.primaryText)
                Spacer()
                Text("\(completedCount)/\(store.rituals.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(MoriTheme.secondaryText)
                    .monospacedDigit()
            }

            ProgressView(value: store.todayCompletion)
                .tint(MoriTheme.mint)

            VStack(alignment: .leading, spacing: 7) {
                Text(progressMessage)
                    .font(.subheadline)
                    .foregroundStyle(MoriTheme.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var progressMessage: String {
        if store.rituals.isEmpty { return "오른쪽 위 + 버튼으로 첫 루틴을 만들어 보세요." }
        if completedCount == store.rituals.count { return "오늘의 루틴을 모두 마쳤어요." }
        if completedCount == 0 { return "하나를 선택해 가볍게 시작해 보세요." }
        return "\(store.rituals.count - completedCount)개 남았어요."
    }

    private func ritualRow(_ ritual: Ritual) -> some View {
        let completed = ritual.isCompleted(on: .now)
        let accent = Color.ritual(ritual.accent)

        return HStack(spacing: 15) {
            Button {
                activeRitual = ritual
                MoriHaptics.selection()
            } label: {
                Image(systemName: ritual.symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(accent)
                    .frame(width: 38, height: 38)
                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(ritual.title) 타이머 시작")

            Button {
                activeRitual = ritual
                MoriHaptics.selection()
            } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(ritual.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(completed ? MoriTheme.secondaryText : MoriTheme.primaryText)
                    Text("\(ritual.subtitle) · \(ritual.durationMinutes)분")
                        .font(.caption)
                        .foregroundStyle(MoriTheme.secondaryText)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            Button {
                store.toggle(ritual)
                completed ? MoriHaptics.selection() : MoriHaptics.success()
            } label: {
                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(completed ? MoriTheme.mint : MoriTheme.secondaryText.opacity(0.45))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(completed ? "완료 취소" : "완료로 표시")
        }
        .padding(.vertical, 4)
    }
}

private struct AddRitualView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var duration = 5
    @State private var symbol = "sparkles"
    @State private var accent: RitualAccent = .mint

    private let symbols = ["sparkles", "figure.walk", "book.fill", "cup.and.saucer.fill", "brain.head.profile", "music.note"]

    var body: some View {
        NavigationStack {
            Form {
                Section("이름") {
                    TextField("예: 10분 산책하기", text: $title)
                }

                Section("시간") {
                    Stepper("\(duration)분", value: $duration, in: 1...60, step: 1)
                }

                Section("아이콘") {
                    HStack(spacing: 8) {
                            ForEach(symbols, id: \.self) { item in
                                Button {
                                    symbol = item
                                    MoriHaptics.selection()
                                } label: {
                                    Image(systemName: item)
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(symbol == item ? MoriTheme.onAccent : MoriTheme.primaryText)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 42)
                                        .background(symbol == item ? MoriTheme.mint : MoriTheme.surfaceRaised, in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(item)
                                .accessibilityAddTraits(symbol == item ? .isSelected : [])
                            }
                    }
                }

                Section("색상") {
                    HStack(spacing: 18) {
                            ForEach(RitualAccent.allCases, id: \.self) { item in
                                Button {
                                    accent = item
                                    MoriHaptics.selection()
                                } label: {
                                    Circle()
                                        .fill(Color.ritual(item))
                                        .frame(width: 35, height: 35)
                                        .overlay {
                                            Circle()
                                                .stroke(MoriTheme.primaryText, lineWidth: accent == item ? 2 : 0)
                                                .padding(-4)
                                        }
                                }
                                .accessibilityLabel("색상 \(item.rawValue)")
                                .accessibilityAddTraits(accent == item ? .isSelected : [])
                            }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(MoriTheme.background)
            .navigationTitle("새 루틴")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        store.addRitual(title: title.trimmingCharacters(in: .whitespacesAndNewlines), duration: duration, symbol: symbol, accent: accent)
                        MoriHaptics.success()
                        dismiss()
                    } label: {
                        Text("추가")
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct RitualTimerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let ritual: Ritual

    @State private var remainingSeconds: Int
    @State private var running = false
    @State private var timer: Timer?

    init(ritual: Ritual) {
        self.ritual = ritual
        _remainingSeconds = State(initialValue: ritual.durationMinutes * 60)
    }

    private var totalSeconds: Int { ritual.durationMinutes * 60 }
    private var progress: Double { 1 - Double(remainingSeconds) / Double(max(totalSeconds, 1)) }

    var body: some View {
        ZStack {
            MoriTheme.background.ignoresSafeArea()
            VStack(spacing: 30) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .frame(width: 42, height: 42)
                            .background(MoriTheme.surface, in: Circle())
                    }
                    Spacer()
                    Text("집중 루틴")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MoriTheme.secondaryText)
                    Spacer()
                    Color.clear.frame(width: 42, height: 42)
                }

                Spacer()

                ZStack {
                    ProgressRing(progress: progress, lineWidth: 12, color: Color.ritual(ritual.accent))
                        .frame(width: 260, height: 260)
                    VStack(spacing: 10) {
                        Image(systemName: ritual.symbol)
                            .font(.system(size: 27, weight: .semibold))
                            .foregroundStyle(Color.ritual(ritual.accent))
                        Text(String(format: "%02d:%02d", remainingSeconds / 60, remainingSeconds % 60))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(ritual.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(MoriTheme.secondaryText)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(ritual.title), 남은 시간 \(remainingSeconds / 60)분 \(remainingSeconds % 60)초")

                Spacer()

                Button {
                    running ? pause() : start()
                } label: {
                    Image(systemName: running ? "pause.fill" : "play.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(MoriTheme.onAccent)
                        .frame(width: 72, height: 72)
                        .background(Color.ritual(ritual.accent), in: Circle())
                }
                .accessibilityLabel(running ? "일시정지" : "시작")

                Button("완료로 표시") {
                    if !ritual.isCompleted(on: .now) { store.toggle(ritual) }
                    MoriHaptics.success()
                    dismiss()
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(MoriTheme.secondaryText)
            }
            .padding(20)
            .padding(.bottom, 24)
            .foregroundStyle(MoriTheme.primaryText)
        }
        .onDisappear { timer?.invalidate() }
    }

    private func start() {
        running = true
        MoriHaptics.selection()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard remainingSeconds > 0 else {
                    pause()
                    if !ritual.isCompleted(on: .now) { store.toggle(ritual) }
                    MoriHaptics.success()
                    return
                }
                remainingSeconds -= 1
            }
        }
    }

    private func pause() {
        running = false
        timer?.invalidate()
        timer = nil
    }
}
