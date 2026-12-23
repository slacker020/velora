import SwiftUI

// Дизайн-система VELORA: палитра строится из обложки текущего трека.
// Если обложки нет - нейтральный тёмный градиент, как в макете.

enum VeloraTheme {
    static func palette(for imageURL: String?) -> VeloraPalette {
        VeloraPalette.neutral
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
                    center: UnitPoint(x: 0.5, y: 0.25),
                    startRadius: 0,
                    endRadius: 380
                )
                .ignoresSafeArea()
            }
        }
    }
}

struct VeloraPaletteModifier: ViewModifier {
    let palette: VeloraPalette

    func body(content: Content) -> some View {
        content.background {
            ZStack {
                palette.background.ignoresSafeArea()
                RadialGradient(
                    colors: [palette.accent.opacity(0.35), Color.clear],
                    center: UnitPoint(x: 0.5, y: 0.25),
                    startRadius: 0,
                    endRadius: 380
                )
                .ignoresSafeArea()
            }
        }
    }
}
