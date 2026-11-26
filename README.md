# OffLimit

每天 00:00–18:00 自動封鎖指定 App 的 iOS 自律工具，使用 Apple Screen Time API。

選好要限制的 App、類別或網站後，每天 00:00 到 18:00 會自動封鎖，打開時只會看到提醒畫面，18:00 後自動解除。

## 功能
- **自動排程封鎖**：由系統在背景執行，App 不需要開著
- **自訂封鎖畫面**：打開被封鎖的 App 時顯示提醒
- **防衝動解鎖**：封鎖時段內無法停用排程，也不能移除已封鎖的 App，只能新增
- **嚴格模式**：封鎖時段內禁止刪除 App，避免刪掉 OffLimit 來作弊

技術：SwiftUI、FamilyControls、ManagedSettings、DeviceActivity、App Groups，需要 iOS 16 以上。

## 架構
| Target | 用途 |
|---|---|
| `OffLimit`（主 App） | 授權、選 App、啟用排程 |
| `OffLimitMonitor`（DeviceActivity Monitor extension） | 系統在 00:00 喚醒它套用封鎖，18:00 解除（App 不用開著） |
| `OffLimitShield`（Shield Configuration extension） | 自訂被擋住時看到的畫面 |
| `Shared/` | 共用邏輯，透過 App Group 共享已選的 App |

## 建置步驟（需要 Mac + Xcode 15 以上 + 實體 iPhone，模擬器不支援）
1. `brew install xcodegen`
2. 在 `project.yml` 填入 `DEVELOPMENT_TEAM`（Bundle ID 為 `com.brianeilihsu.offlimit`，App Group 為 `group.com.brianeilihsu.offlimit`；fork 的話請換成自己的）
3. `xcodegen` → 開啟 `OffLimit.xcodeproj`
4. 在三個 target 的 Signing & Capabilities 確認有 **Family Controls** 和 **App Groups**
5. 接上 iPhone 執行

## 注意事項
- **Family Controls 權限**：開發階段直接可用（Development）；若要上架 App Store，需向 Apple 申請 Distribution 版 entitlement：https://developer.apple.com/contact/request/family-controls-distribution
- 封鎖時段內 App 會鎖住設定：不能停用、不能移除已封鎖的 App（只能新增）。
- 「嚴格模式」會在封鎖時段禁止刪除任何 App，防止你刪掉 OffLimit 作弊。
- 系統限制：使用者仍可到「設定 → 螢幕使用時間」撤銷授權，這是 Apple 個人授權模式的設計，無法完全阻止。
