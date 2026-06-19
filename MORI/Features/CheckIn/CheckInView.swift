import SwiftUI

struct CheckInView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let date: Date

    @State private var mood: MoodKind = .steady
    @State private var energy = 0.62
    @State private var calm = 0.68
    @State private var note = ""
    @FocusState private var noteFocused: Bool

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    moodSection
                    levelSection
                    noteSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 110)
            }
            .background(MoriTheme.background)
            .navigationTitle(date.formatted(.dateTime.locale(Locale(identifier: "ko_KR")).month().day()) + " 체크인")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                saveButton
            }
        }
        .onAppear {
            guard let entry = store.entry(on: date) else { return }
            mood = entry.mood
            energy = entry.energy
            calm = entry.calm
            note = entry.note
        }
    }

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                title: "지금 기분은 어떤가요?",
                description: "가장 가까운 하나를 골라주세요."
            )

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(MoodKind.allCases) { item in
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            mood = item
                        }
                        MoriHaptics.selection()
                    } label: {
                        VStack(spacing: 9) {
                            Image(systemName: item.symbol)
                                .font(.title3.weight(.semibold))
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(mood == item ? MoriTheme.onAccent : MoriTheme.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 82)
                        .background(
                            mood == item ? MoriTheme.mint : MoriTheme.surface,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(mood == item ? Color.clear : MoriTheme.hairline)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(mood == item ? .isSelected : [])
                }
            }
        }
    }

    private var levelSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                title: "몸과 마음의 상태",
                description: "정확한 숫자보다 지금 느껴지는 정도면 충분해요."
            )

            VStack(spacing: 22) {
                levelSlider(
                    title: "에너지",
                    lowLabel: "고요함",
                    highLabel: "생생함",
                    value: $energy,
                    color: MoriTheme.apricot,
                    symbol: "bolt.fill"
                )

                Divider()

                levelSlider(
                    title: "마음의 여유",
                    lowLabel: "팽팽함",
                    highLabel: "편안함",
                    value: $calm,
                    color: MoriTheme.sky,
                    symbol: "water.waves"
                )
            }
            .padding(16)
            .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func levelSlider(
        title: String,
        lowLabel: String,
        highLabel: String,
        value: Binding<Double>,
        color: Color,
        symbol: String
    ) -> some View {
        VStack(spacing: 11) {
            HStack {
                Label(title, systemImage: symbol)
                    .font(.headline)
                    .foregroundStyle(MoriTheme.primaryText)
                Spacer()
                Text("\(Int(value.wrappedValue * 100))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(color)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }

            Slider(value: value, in: 0...1, step: 0.01)
                .tint(color)

            HStack {
                Text(lowLabel)
                Spacer()
                Text(highLabel)
            }
            .font(.caption)
            .foregroundStyle(MoriTheme.secondaryText)
        }
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                title: "메모",
                description: "선택 사항"
            )

            TextField("지금 떠오르는 생각을 적어보세요", text: $note, axis: .vertical)
                .focused($noteFocused)
                .lineLimit(4...8)
                .font(.body)
                .padding(16)
                .background(MoriTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(noteFocused ? MoriTheme.mint : MoriTheme.hairline, lineWidth: 1)
                }
        }
    }

    private func sectionHeader(title: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(MoriTheme.primaryText)
            Text(description)
                .font(.subheadline)
                .foregroundStyle(MoriTheme.secondaryText)
        }
    }

    private var saveButton: some View {
        Button {
            store.saveCheckIn(energy: energy, calm: calm, mood: mood, note: note, date: date)
            MoriHaptics.success()
            dismiss()
        } label: {
            Text(store.entry(on: date) == nil ? "체크인 저장" : "변경사항 저장")
                .font(.headline)
                .foregroundStyle(MoriTheme.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 14))
        .tint(MoriTheme.mint)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }
}
