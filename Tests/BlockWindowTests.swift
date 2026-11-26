import Foundation
import Testing

struct BlockWindowTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Taipei")!
        return calendar
    }()

    private func date(hour: Int, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 26, hour: hour, minute: minute))!
    }

    @Test("時段內的時間算在封鎖中", arguments: [(0, 0), (9, 30), (17, 59)])
    func insideWindowIsBlocked(hour: Int, minute: Int) {
        #expect(BlockWindow.contains(date(hour: hour, minute: minute), calendar: calendar))
    }

    @Test("時段外的時間不算封鎖", arguments: [(18, 0), (20, 15), (23, 59)])
    func outsideWindowIsNotBlocked(hour: Int, minute: Int) {
        #expect(!BlockWindow.contains(date(hour: hour, minute: minute), calendar: calendar))
    }

    @Test("顯示文字與時段常數一致")
    func labelsMatchConstants() {
        #expect(BlockWindow.label == "00:00 – 18:00")
        #expect(BlockWindow.endLabel == "18:00")
    }
}
