import SwiftUI

// Дизайн-система VELORA: палитра строится из обложки текущего трека.
// Если обложки нет - нейтральный тёмный градиент, как в макете.

enum VeloraTheme {
    static func palette(for imageURL: String?) -> VeloraPalette {
        // Синхронная заглушка для превью; реальная палитра приходит асинхронно в PlayerManager.
        // Здесь возвращаем нейтральную, чтобы UI не мигал.
        return VeloraPalette.neutral
    }

    static let defaultPalette: VeloraPalette = .neutral
}

extension View {
    func veloraAdaptiveBackground(palette: VeloraPalette) -> some View {
        background {
            ZStack {
                palette.background.ignoresSafeArea()
                RadialGradient(
                    colors: [palette.accent.opacity(0.35), Color.clear],
                    gradientStyle: .init(center: .init(x: 0.5, y: 0.25), radius: 0.7)
                ).ignoresSafeArea()
            }
        }
    }
}

struct VeloraPaletteModifier: ViewModifier {
    let palette: VeloraPalette
    func body(content: Subview) -> Subview {
        content.background {
            ZStack {
                palette.background.ignoresSafeArea()
                RadialGradient(
                    colors: [palette.accent.opacity(0.35), Color.clear],
                    gradientStyle: .init(center: .init(x: 0.5, y: 0.25), radius: 0.7)
                ).ignoresSafeArea()
            }
        }
    }
}
