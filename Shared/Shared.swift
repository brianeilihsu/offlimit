import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

/// App 與 Monitor extension 共用的設定與封鎖邏輯（透過 App Group 共享資料）
enum Shared {
    static let appGroup = "group.com.example.offlimit"   // ← 與 entitlements 一致
    static let defaults = UserDefaults(suiteName: appGroup)!

    static let activityName = DeviceActivityName("daily.block")
    static let storeName = ManagedSettingsStore.Name("daily.block")

    /// 封鎖時段：每天 00:00 ~ 18:00
    static let startHour = 0
    static let endHour = 18

    private static let selectionKey = "selection"
    private static let strictKey = "strictMode"

    // MARK: - 已選的 App

    static func loadSelection() -> FamilyActivitySelection {
        guard let data = defaults.data(forKey: selectionKey),
              let sel = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return FamilyActivitySelection() }
        return sel
    }

    static func saveSelection(_ selection: FamilyActivitySelection) {
        defaults.set(try? PropertyListEncoder().encode(selection), forKey: selectionKey)
    }

    /// 嚴格模式：封鎖時段內禁止刪除 App（避免刪掉本 App 來作弊）
    static var strictMode: Bool {
        get { defaults.bool(forKey: strictKey) }
        set { defaults.set(newValue, forKey: strictKey) }
    }

    // MARK: - 套用 / 解除封鎖

    static func applyShield() {
        let sel = loadSelection()
        let store = ManagedSettingsStore(named: storeName)
        store.shield.applications = sel.applicationTokens.isEmpty ? nil : sel.applicationTokens
        store.shield.applicationCategories = sel.categoryTokens.isEmpty ? nil : .specific(sel.categoryTokens)
        store.shield.webDomains = sel.webDomainTokens.isEmpty ? nil : sel.webDomainTokens
        store.application.denyAppRemoval = strictMode ? true : nil
    }

    static func clearShield() {
        ManagedSettingsStore(named: storeName).clearAllSettings()
    }

    // MARK: - 時段

    static var schedule: DeviceActivitySchedule {
        DeviceActivitySchedule(
            intervalStart: DateComponents(hour: startHour, minute: 0),
            intervalEnd: DateComponents(hour: endHour, minute: 0),
            repeats: true
        )
    }

    static func isInBlockWindow(_ date: Date = .now) -> Bool {
        let h = Calendar.current.component(.hour, from: date)
        return h >= startHour && h < endHour
    }
}
