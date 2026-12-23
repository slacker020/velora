import SwiftData
import Foundation

@MainActor
@Model
final class AppSettings {
    @PrimaryKey var id: UUID = UUID()
    var themeRaw: String = ThemeMode.system.rawValue
    var transparency: Double = 0.6
    var wifiOnlyDownloads: Bool = true
    var downloadQualityRaw: String = AudioQuality.auto.rawValue
    var animationsEnabled: Bool = true
    var sleepTimerMinutes: Int = 0
    var equalizerEnabled: Bool = false
    var equalizerBass: Double = 0
    var equalizerMid: Double = 0
    var equalizerTreble: Double = 0
    var equalizerPresetRaw: String = "Flat"

    var theme: ThemeMode {
        get { ThemeMode(rawValue: themeRaw) ?? .system }
        set { themeRaw = newValue.rawValue }
    }

    var downloadQuality: AudioQuality {
        get { AudioQuality(rawValue: downloadQualityRaw) ?? .auto }
        set { downloadQualityRaw = newValue.rawValue }
    }

    var equalizerPreset: EqualizerPreset {
        get { EqualizerPreset(rawValue: equalizerPresetRaw) ?? .flat }
        set { equalizerPresetRaw = newValue.rawValue }
    }

    init() {}
}

enum ThemeMode: String, Codable {
    case light
    case dark
    case system
}

enum AudioQuality: String, Codable {
    case auto
    case low
    case medium
    case high
    case lossless
}

enum EqualizerPreset: String, Codable {
    case flat
    case bassBoost
    case trebleBoost
    case vocal
    case electronic
    case acoustic
}
