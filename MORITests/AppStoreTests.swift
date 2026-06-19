import XCTest
@testable import MORI

@MainActor
final class AppStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "MORITests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testNewStoreContainsStarterRituals() {
        let store = AppStore(defaults: defaults)

        XCTAssertEqual(store.rituals.count, 3)
        XCTAssertEqual(store.todayCompletion, 0)
    }

    func testCheckInReplacesTodaysExistingEntry() {
        let store = AppStore(defaults: defaults)

        store.saveCheckIn(energy: 0.4, calm: 0.5, mood: .cloudy, note: "첫 기록")
        store.saveCheckIn(energy: 0.8, calm: 0.9, mood: .radiant, note: "수정 기록")

        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.todayEntry?.energy, 0.8)
        XCTAssertEqual(store.todayEntry?.note, "수정 기록")
    }

    func testRitualTogglePersistsAcrossStoreInstances() {
        let store = AppStore(defaults: defaults)
        let ritual = try! XCTUnwrap(store.rituals.first)

        store.toggle(ritual)

        let reloaded = AppStore(defaults: defaults)
        XCTAssertTrue(try! XCTUnwrap(reloaded.rituals.first).isCompleted(on: .now))
        XCTAssertEqual(reloaded.todayCompletion, 1.0 / 3.0, accuracy: 0.001)
    }

    func testCheckInCanBeSavedForAPastDateWithoutReplacingToday() {
        let store = AppStore(defaults: defaults)
        let pastDate = Calendar.current.date(byAdding: .day, value: -3, to: .now)!

        store.saveCheckIn(energy: 0.8, calm: 0.7, mood: .radiant, note: "오늘")
        store.saveCheckIn(energy: 0.3, calm: 0.4, mood: .cloudy, note: "지난 기록", date: pastDate)

        XCTAssertEqual(store.entries.count, 2)
        XCTAssertEqual(store.todayEntry?.note, "오늘")
        XCTAssertEqual(store.entry(on: pastDate)?.note, "지난 기록")
    }

    func testRitualCompletionIsCalculatedForSelectedDate() {
        let store = AppStore(defaults: defaults)
        let ritual = try! XCTUnwrap(store.rituals.first)
        let pastDate = Calendar.current.date(byAdding: .day, value: -2, to: .now)!

        store.toggle(ritual, on: pastDate)

        XCTAssertEqual(store.completion(on: pastDate), 1.0 / 3.0, accuracy: 0.001)
        XCTAssertEqual(store.todayCompletion, 0)
    }

    func testDayKeyIgnoresTimeOfDay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = calendar.date(from: DateComponents(year: 2024, month: 6, day: 17, hour: 8))!
        let evening = calendar.date(from: DateComponents(year: 2024, month: 6, day: 17, hour: 20))!

        XCTAssertEqual(
            Ritual.dayKey(for: morning, calendar: calendar),
            Ritual.dayKey(for: evening, calendar: calendar)
        )
    }
}
