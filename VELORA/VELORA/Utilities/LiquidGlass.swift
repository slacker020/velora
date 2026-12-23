import SwiftUI

// Liquid Glass: на iOS 26+ используется настоящий API glassEffect.
// На iOS 25 и ниже - fallback: полупрозрачный материал, граница и блик.
extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 20,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        modifier { view in
            if #available(iOS 26.0, *) {
                // Настоящий Liquid Glass API (iOS 26+)
                view
                    .glassEffect()
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill((tint ?? Color.white.opacity(0.08)))
                            .padding(0.5)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    }
                    .shadow(radius: 12, yRadius: 4)
            } else {
                view
                    .background(.ultraThickMaterial.opacity(0.6))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill((tint ?? Color.white.opacity(0.08)))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    }
                    .shadow(radius: 12, yRadius: 4)
            }
        }
    }
}

extension View {
    func veloraGlassCapsule(
        cornerRadius: CGFloat = 16,
        tint: Color? = nil
    ) -> some View {
        liquidGlass(cornerRadius: cornerRadius, tint: tint)
    }
}
