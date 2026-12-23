import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var playerManager: PlayerManager
    @EnvironmentObject var downloadManager: DownloadManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        ZStack {
            playerManager.palette.background.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Настройки")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 42, height: 42)
                                .liquidGlass(cornerRadius: 21)
                        }
                        .buttonStyle(.plain)
                    }

                    sectionLabel("Тема")
                    Picker("Тема", selection: Binding(
                        get: { viewModel.settings?.theme ?? .system },
                        set: { viewModel.toggleTheme($0) }
                    )) {
                        Text("Светлая").tag(ThemeMode.light)
                        Text("Тёмная").tag(ThemeMode.dark)
                        Text("Системная").tag(ThemeMode.system)
                    }
                    .pickerStyle(.segmented)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    sectionLabel("Интенсивность стекла")
                    Slider(
                        value: Binding(
                            get: { viewModel.settings?.transparency ?? 0.6 },
                            set: { viewModel.updateTransparency($0) }
                        ),
                        in: 0.1...1.0
                    )
                    .tint(.white)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    Toggle(isOn: Binding(
                        get: { viewModel.settings?.wifiOnlyDownloads ?? true },
                        set: { viewModel.toggleWifiOnly($0) }
                    )) {
                        Text("Загрузка только по Wi-Fi")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .tint(.cyan)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    sectionLabel("Качество музыки")
                    Picker("Качество музыки", selection: Binding(
                        get: { viewModel.settings?.downloadQuality ?? .auto },
                        set: { viewModel.updateQuality($0) }
                    )) {
                        Text("Авто").tag(AudioQuality.auto)
                        Text("Низкое").tag(AudioQuality.low)
                        Text("Среднее").tag(AudioQuality.medium)
                        Text("Высокое").tag(AudioQuality.high)
                        Text("Lossless").tag(AudioQuality.lossless)
                    }
                    .pickerStyle(.segmented)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    Toggle(isOn: Binding(
                        get: { viewModel.settings?.animationsEnabled ?? true },
                        set: { viewModel.toggleAnimations($0) }
                    )) {
                        Text("Анимации")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .tint(.cyan)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    sectionLabel("Таймер сна: \(viewModel.settings?.sleepTimerMinutes ?? 0) мин")
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.settings?.sleepTimerMinutes ?? 0) },
                            set: { newValue in
                                let minutes = Int(newValue)
                                viewModel.settings?.sleepTimerMinutes = minutes
                                playerManager.setSleepTimer(minutes: minutes)
                            }
                        ),
                        in: 0...120,
                        step: 5
                    )
                    .tint(.white)
                    .padding(12)
                    .liquidGlass(cornerRadius: 16)

                    sectionLabel("Эквалайзер")
                    equalizerRow(title: "Низкие", value: Binding(
                        get: { viewModel.settings?.equalizerBass ?? 0 },
                        set: { viewModel.settings?.equalizerBass = $0 }
                    ))
                    equalizerRow(title: "Средние", value: Binding(
                        get: { viewModel.settings?.equalizerMid ?? 0 },
                        set: { viewModel.settings?.equalizerMid = $0 }
                    ))
                    equalizerRow(title: "Высокие", value: Binding(
                        get: { viewModel.settings?.equalizerTreble ?? 0 },
                        set: { viewModel.settings?.equalizerTreble = $0 }
                    ))

                    Button {
                        downloadManager.clearCache(context: modelContext)
                    } label: {
                        Text("Очистка кеша")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .liquidGlass(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .onAppear {
            Task { await viewModel.load(context: modelContext) }
        }
        .onDisappear {
            viewModel.save(context: modelContext)
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.headline.weight(.bold))
            .foregroundColor(.white)
    }

    private func equalizerRow(title: String, value: Binding<Double>) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(.white)
                .frame(width: 74, alignment: .leading)
            Slider(value: value, in: -12...12)
                .tint(.white)
        }
        .padding(12)
        .liquidGlass(cornerRadius: 16)
    }
}
