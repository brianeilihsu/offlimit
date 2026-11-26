import SwiftUI
import FamilyControls

struct ContentView: View {
    @EnvironmentObject var manager: BlockManager
    @State private var showPicker = false
    @State private var draft = FamilyActivitySelection()

    var body: some View {
        NavigationStack {
            Group {
                if manager.isAuthorized {
                    // 每分鐘重繪一次，跨過 00:00 / 18:00 時狀態與鎖定會自動更新
                    TimelineView(.everyMinute) { _ in mainForm }
                } else {
                    authView
                }
            }
            .navigationTitle("OffLimit")
        }
        .alert("提醒", isPresented: Binding(
            get: { manager.errorMessage != nil },
            set: { if !$0 { manager.errorMessage = nil } })
        ) { Button("好") {} } message: { Text(manager.errorMessage ?? "") }
    }

    private var authView: some View {
        VStack(spacing: 20) {
            Image(systemName: "hourglass").font(.system(size: 60))
            Text("需要「螢幕使用時間」權限才能封鎖 App").multilineTextAlignment(.center)
            Button("授權") { Task { await manager.requestAuthorization() } }
                .buttonStyle(.borderedProminent)
        }.padding()
    }

    private var mainForm: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: statusIcon).foregroundStyle(statusColor).font(.title2)
                    VStack(alignment: .leading) {
                        Text(statusTitle).font(.headline)
                        Text("每天 \(BlockWindow.label) 封鎖").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }

            Section("要封鎖的 App") {
                Button {
                    draft = manager.selection
                    showPicker = true
                } label: {
                    HStack {
                        Text("選擇 App / 類別 / 網站")
                        Spacer()
                        Text("\(manager.selectedCount) 項").foregroundStyle(.secondary)
                    }
                }
                .familyActivityPicker(isPresented: $showPicker, selection: $draft)
                .onChange(of: showPicker) { open in
                    if !open { manager.updateSelection(draft) }
                }
            }

            Section {
                Toggle("嚴格模式（封鎖時禁止刪除 App）", isOn: $manager.strictMode)
                    .disabled(manager.isLocked)
            } footer: {
                Text("開啟後，封鎖時段內無法刪除手機上的任何 App，避免刪掉 OffLimit 來作弊。")
            }

            Section {
                if manager.isActive {
                    Button("停用排程", role: .destructive) { manager.deactivate() }
                        .disabled(manager.isLocked)
                    if manager.isLocked {
                        Text("封鎖時段中無法停用，\(BlockWindow.endLabel) 後才能修改。")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                } else {
                    Button("啟用每日封鎖") { manager.activate() }
                }
            }
        }
    }

    private var statusTitle: String {
        guard manager.isActive else { return "未啟用" }
        return Shared.isInBlockWindow() ? "封鎖中 🔒" : "目前可使用"
    }
    private var statusIcon: String { manager.isActive ? "lock.fill" : "lock.open" }
    private var statusColor: Color { manager.isActive ? .orange : .gray }
}
