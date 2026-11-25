import DeviceActivity
import Foundation

/// 系統在時段開始／結束時喚醒這個 extension（即使主 App 沒開）
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        guard activity == Shared.activityName else { return }
        Shared.applyShield()      // 00:00 開始封鎖
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        guard activity == Shared.activityName else { return }
        Shared.clearShield()      // 18:00 解除
    }
}
