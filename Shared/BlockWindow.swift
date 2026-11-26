import Foundation

/// 封鎖時段的唯一來源。只依賴 Foundation，主 App、Monitor、Shield 與測試都能共用。
enum BlockWindow {
    /// 每天 00:00 開始封鎖
    static let startHour = 0
    /// 每天 18:00 解除封鎖
    static let endHour = 18

    /// 顯示用的時段文字，例如「00:00 – 18:00」
    static var label: String { "\(format(startHour)) – \(format(endHour))" }

    /// 顯示用的解除時間，例如「18:00」
    static var endLabel: String { format(endHour) }

    static func contains(_ date: Date = .now, calendar: Calendar = .current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= startHour && hour < endHour
    }

    private static func format(_ hour: Int) -> String {
        String(format: "%02d:00", hour)
    }
}
