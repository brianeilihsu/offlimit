import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import os

/// App 與 Monitor extension 共用的設定與封鎖邏輯（透過 App Group 共享資料）
enum Shared {
    static let appGroup = "group.com.brianeilihsu.offlimit"   // ← 與 entitlements 一致
    static let defaults: UserDefaults = {
        guard let defaults = UserDefaults(suiteName: appGroup) else {
            preconditionFailure("無法開啟 App Group「\(appGroup)」，請確認 entitlements 設定")
        }
        return defaults
    }()

    static let activityName = DeviceActivityName("daily.block")
    static let storeName = ManagedSettingsStore.Name("daily.block")

    private static let selectionKey = "selection"
    private static let strictKey = "strictMode"
    private static let logger = Logger(subsystem: appGroup, category: "Shared")

    // MARK: - 已選的 App

    /// 讀不到或解碼失敗時回傳空選擇，並記錄錯誤（extension 沒有 UI 可以顯示）
    static func loadSelection() -> FamilyActivitySelection {
        guard let data = defaults.data(forKey: selectionKey) else { return FamilyActivitySelection() }
        do {
            return try PropertyListDecoder().decode(FamilyActivitySelection.self, from: data)
        } catch {
            logger.error("解碼已選 App 失敗：\(error.localizedDescription, privacy: .public)")
            return FamilyActivitySelection()
        }
    }

    static func saveSelection(_ selection: FamilyActivitySelection) throws {
        let data = try PropertyListEncoder().encode(selection)
        defaults.set(data, forKey: selectionKey)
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
            intervalStart: DateComponents(hour: BlockWindow.startHour, minute: 0),
            intervalEnd: DateComponents(hour: BlockWindow.endHour, minute: 0),
            repeats: true
        )
    }

    static func isInBlockWindow(_ date: Date = .now) -> Bool {
        BlockWindow.contains(date)
    }
}
