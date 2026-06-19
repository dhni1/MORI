import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var entries: [MoodEntry] = []
    @Published private(set) var rituals: [Ritual] = []

    private let defaults: UserDefaults
    private let calendar: Calendar
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Key {
        static let entries = "mori.entries.v1"
        static let rituals = "mori.rituals.v1"
    }

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
        load()
    }

    var todayEntry: MoodEntry? {
        entry(on: .now)
    }

    var todayCompletion: Double {
        completion(on: .now)
    }

    func entry(on date: Date) -> MoodEntry? {
        entries.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func completion(on date: Date) -> Double {
        guard !rituals.isEmpty else { return 0 }
        let completed = rituals.filter { $0.isCompleted(on: date, calendar: calendar) }.count
        return Double(completed) / Double(rituals.count)
    }

    var currentStreak: Int {
        let activeDays = Set(entries.map { Ritual.dayKey(for: $0.date, calendar: calendar) })
        var streak = 0
        for offset in 0..<365 {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: .now) else { break }
            if activeDays.contains(Ritual.dayKey(for: date, calendar: calendar)) {
                streak += 1
            } else if offset > 0 || todayEntry != nil {
                break
            }
        }
        return streak
    }

    func entries(inLastDays dayCount: Int, from date: Date = .now) -> [MoodEntry] {
        guard let start = calendar.date(byAdding: .day, value: -(dayCount - 1), to: calendar.startOfDay(for: date)) else {
            return entries
        }
        return entries.filter { $0.date >= start && $0.date <= date }.sorted { $0.date < $1.date }
    }

    func saveCheckIn(energy: Double, calm: Double, mood: MoodKind, note: String, date: Date = .now) {
        entries.removeAll { calendar.isDate($0.date, inSameDayAs: date) }
        entries.insert(
            MoodEntry(
                date: date,
                energy: energy,
                calm: calm,
                mood: mood,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines)
            ),
            at: 0
        )
        persistEntries()
    }

    func toggle(_ ritual: Ritual, on date: Date = .now) {
        guard let index = rituals.firstIndex(where: { $0.id == ritual.id }) else { return }
        let key = Ritual.dayKey(for: date, calendar: calendar)
        if rituals[index].completedDayKeys.contains(key) {
            rituals[index].completedDayKeys.remove(key)
        } else {
            rituals[index].completedDayKeys.insert(key)
        }
        persistRituals()
    }

    func addRitual(title: String, duration: Int, symbol: String, accent: RitualAccent) {
        let ritual = Ritual(
            title: title,
            subtitle: "나를 위한 작은 약속",
            symbol: symbol,
            durationMinutes: duration,
            accent: accent
        )
        rituals.append(ritual)
        persistRituals()
    }

    func removeRitual(at offsets: IndexSet) {
        rituals.remove(atOffsets: offsets)
        persistRituals()
    }

    private func load() {
        if let data = defaults.data(forKey: Key.entries),
           let saved = try? decoder.decode([MoodEntry].self, from: data) {
            entries = saved
        }

        if let data = defaults.data(forKey: Key.rituals),
           let saved = try? decoder.decode([Ritual].self, from: data) {
            rituals = saved
        } else {
            rituals = Self.defaultRituals
            persistRituals()
        }
    }

    private func persistEntries() {
        guard let data = try? encoder.encode(entries) else { return }
        defaults.set(data, forKey: Key.entries)
    }

    private func persistRituals() {
        guard let data = try? encoder.encode(rituals) else { return }
        defaults.set(data, forKey: Key.rituals)
    }

    private static let defaultRituals: [Ritual] = [
        Ritual(
            title: "아침 햇빛 만나기",
            subtitle: "창가에서 천천히 호흡해요",
            symbol: "sun.horizon.fill",
            durationMinutes: 5,
            accent: .apricot
        ),
        Ritual(
            title: "한 컵의 여백",
            subtitle: "물 한 잔과 함께 잠깐 멈춰요",
            symbol: "drop.fill",
            durationMinutes: 2,
            accent: .sky
        ),
        Ritual(
            title: "생각 비우기",
            subtitle: "오늘의 마음을 세 줄로 적어요",
            symbol: "pencil.and.scribble",
            durationMinutes: 7,
            accent: .lavender
        )
    ]
}
