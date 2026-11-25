import Foundation
import FamilyControls
import DeviceActivity
import SwiftUI

@MainActor
final class BlockManager: ObservableObject {
    @Published var selection = Shared.loadSelection()
    @Published var isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    @Published var isActive = false
    @Published var strictMode = Shared.strictMode
    @Published var errorMessage: String?

    private let center = DeviceActivityCenter()

    init() {
        isActive = center.activities.contains(Shared.activityName)
    }

    /// 封鎖時段內鎖定設定，避免自己一時衝動把它關掉
    var isLocked: Bool { isActive && Shared.isInBlockWindow() }

    var selectedCount: Int {
        selection.applicationTokens.count + selection.categoryTokens.count + selection.webDomainTokens.count
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            errorMessage = "授權失敗：\(error.localizedDescription)"
        }
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func activate() {
        guard selectedCount > 0 else { errorMessage = "請先選擇要封鎖的 App"; return }
        Shared.saveSelection(selection)
        Shared.strictMode = strictMode
        do {
            center.stopMonitoring([Shared.activityName])
            try center.startMonitoring(Shared.activityName, during: Shared.schedule)
            // 在時段中途開啟時立即生效
            if Shared.isInBlockWindow() { Shared.applyShield() } else { Shared.clearShield() }
            isActive = true
        } catch {
            errorMessage = "啟用失敗：\(error.localizedDescription)"
        }
    }

    func deactivate() {
        guard !isLocked else { return }
        center.stopMonitoring([Shared.activityName])
        Shared.clearShield()
        isActive = false
    }

    /// 封鎖中只允許「新增」App，不允許移除
    func updateSelection(_ new: FamilyActivitySelection) {
        if isLocked {
            let shrinks = !selection.applicationTokens.isSubset(of: new.applicationTokens)
                || !selection.categoryTokens.isSubset(of: new.categoryTokens)
                || !selection.webDomainTokens.isSubset(of: new.webDomainTokens)
            if shrinks { errorMessage = "封鎖時段內只能新增，不能移除 App"; return }
        }
        selection = new
        if isActive {
            Shared.saveSelection(new)
            if Shared.isInBlockWindow() { Shared.applyShield() }
        }
    }
}
