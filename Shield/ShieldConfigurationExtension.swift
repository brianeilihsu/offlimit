import ManagedSettings
import ManagedSettingsUI
import UIKit

/// 自訂打開被封鎖 App 時看到的畫面
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private func make(_ name: String?) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1),
            icon: UIImage(systemName: "moon.zzz.fill"),
            title: .init(text: "現在不是用\(name.map { " \($0) " } ?? "這個 App ")的時間", color: .white),
            subtitle: .init(text: "每天 \(BlockWindow.label) 封鎖中\n\(BlockWindow.endLabel) 之後再來吧", color: .lightGray),
            primaryButtonLabel: .init(text: "好，我去做別的事", color: .black),
            primaryButtonBackgroundColor: .white
        )
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        make(application.localizedDisplayName)
    }
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        make(application.localizedDisplayName)
    }
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        make(webDomain.domain)
    }
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        make(webDomain.domain)
    }
}
