import Foundation

struct MoodEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let energy: Double
    let calm: Double
    let mood: MoodKind
    let note: String

    init(
        id: UUID = UUID(),
        date: Date = .now,
        energy: Double,
        calm: Double,
        mood: MoodKind,
        note: String
    ) {
        self.id = id
        self.date = date
        self.energy = energy
        self.calm = calm
        self.mood = mood
        self.note = note
    }
}

enum MoodKind: String, CaseIterable, Codable, Identifiable {
    case radiant
    case steady
    case soft
    case cloudy
    case drained

    var id: String { rawValue }

    var title: String {
        switch self {
        case .radiant: "빛나요"
        case .steady: "단단해요"
        case .soft: "느긋해요"
        case .cloudy: "복잡해요"
        case .drained: "지쳤어요"
        }
    }

    var symbol: String {
        switch self {
        case .radiant: "sun.max.fill"
        case .steady: "circle.hexagongrid.fill"
        case .soft: "wind"
        case .cloudy: "cloud.fill"
        case .drained: "moon.zzz.fill"
        }
    }
}

struct Ritual: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var subtitle: String
    var symbol: String
    var durationMinutes: Int
    var accent: RitualAccent
    var completedDayKeys: Set<String>

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        symbol: String,
        durationMinutes: Int,
        accent: RitualAccent,
        completedDayKeys: Set<String> = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbol = symbol
        self.durationMinutes = durationMinutes
        self.accent = accent
        self.completedDayKeys = completedDayKeys
    }

    func isCompleted(on date: Date, calendar: Calendar = .current) -> Bool {
        completedDayKeys.contains(Self.dayKey(for: date, calendar: calendar))
    }

    static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
    }
}

enum RitualAccent: String, Codable, CaseIterable {
    case mint
    case apricot
    case lavender
    case sky
}
