import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @Environment(\.modelContext) var modelContext
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("Настройки")
                        .font(.title.bold())
                        .foregroundColor(.white)
                        .frame(alignment: .leading, maxWidth: .infinity)

                    Picker("Тема", selection: Binding(get: { viewModel.settings?.theme ?? .system }, set: { viewModel.toggleTheme($0) })) {
                        Text("Светлая").tag(ThemeMode.light)
                        Text("Тёмная").tag(ThemeMode.dark)
                        Text("Адаптивная").tag(ThemeMode.system)
                    }
                    .padding(12)
                    .liquidGlass(cornerRadius: 12)

                    Slider(value: Binding(get: { viewModel.settings?.transparency ?? 0.6 }, set: { viewModel.updateTransparency($0) }), minValue: 0.1, maxValue: 1.0)
                        .padding(12)
                        .liquidGlass(cornerRadius: 12)

                    Toggle(isOn: Binding(get: { viewModel.settings?.wifiOnlyDownloads ?? true }, set: { viewModel.toggleWifiOnly($0) })) {
                        Text("Загрузка только по Wi-Fi")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .liquidGlass(cornerRadius: 12)

                    Picker("Качество музыки", selection: Binding(get: { viewModel.settings?.downloadQuality ?? .auto }, set: { viewModel.updateQuality($0) })) {
                        Text("Авто").tag(AudioQuality.auto)
                        Text("Низкое").tag(AudioQuality.low)
                        Text("Среднее").tag(AudioQuality.medium)
                        Text("Высокое").tag(AudioQuality.high)
                        Text("Без потерь").tag(AudioQuality.lossless)
                    }
                    .padding(12)
                    .liquidGlass(cornerRadius: 12)

                    Toggle(isOn: Binding(get: { viewModel.settings?.animationsEnabled ?? true }, set: { viewModel.toggleAnimations($0) })) {
                        Text("Анимации")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .liquidGlass(cornerRadius: 12)

                    Text("Таймер сна (минут)")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Slider(value: Binding(get: { Double(viewModel.settings?.sleepTimerMinutes ?? 0) }, set: { viewModel.settings?.sleepTimerMinutes = Int($0) }))
                        .padding(12)
                        .liquidGlass(cornerRadius: 12)

                    Text("Эквалайзер")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    HStack {
                        Slider(value: Binding(get: { viewModel.settings?.equalizerBass ?? 0 }, set: { viewModel.settings?.equalizerBass = $0 }))
                        Text("Низкие")
                            .foregroundColor(.white)
                    }
                    HStack {
                        Slider(value: Binding(get: { viewModel.settings?.equalizerMid ?? 0 }, set: { viewModel.settings?.equalizerMid = $0 }))
                        Text("Средние")
                            .foregroundColor(.white)
                    }
                    HStack {
                        Slider(value: Binding(get: { viewModel.settings?.equalizerTreble ?? 0 }, set: { viewModel.settings?.equalizerTreble = $0 }))
                        Text("Высокие")
                            .foregroundColor(.white)
                    }

                    Button(action: {}) {
                        Text("Очистка кеша")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .liquidGlass(cornerRadius: 12)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
                .padding()
            }
            .onAppear {
                Task { await viewModel.load(context: modelContext) }
            }
        }
    }
}
