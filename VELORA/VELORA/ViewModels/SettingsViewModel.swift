import SwiftUI
import SwiftData
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var settings: AppSettings?
    @Published var cacheSizeMB: Double = 0

    func load(context: ModelContext) async {
        do {
            if let existing = try context.fetch(FetchDescriptor<AppSettings>()).first {
                settings = existing
            } else {
                let newSettings = AppSettings()
                context.insert(newSettings)
                try context.save()
                settings = newSettings
            }
        } catch { }
    }

    func save(context: ModelContext) {
        try? context.save()
    }

    func toggleTheme(_ theme: ThemeMode) {
        settings?.theme = theme
    }

    func updateTransparency(_ value: Double) {
        settings?.transparency = value
    }

    func updateQuality(_ quality: AudioQuality) {
        settings?.downloadQuality = quality
    }

    func toggleWifiOnly(_ value: Bool) {
        settings?.wifiOnlyDownloads = value
    }

    func toggleAnimations(_ value: Bool) {
        settings?.animationsEnabled = value
    }
}
