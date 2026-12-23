import SwiftUI
import SwiftData

@MainActor
@Observable
class SettingsViewModel {
    var settings: AppSettings?
    var cacheSizeMB: Double = 0

    func load(context: ModelContext) async {
        do {
            let descriptor = FetchDescriptor<AppSettings>()
            settings = try context.fetch(descriptor).first ?? AppSettings()
            if settings == nil {
                let newSettings = AppSettings()
                context.insert(newSettings)
                try context.save()
                settings = newSettings
            }
        } catch { }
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
