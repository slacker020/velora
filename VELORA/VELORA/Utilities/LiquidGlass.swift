import SwiftUI

// Liquid Glass: на iOS 26+ используется настоящий API glassEffect.
// На более старых версиях - fallback: полупрозрачный материал и граница.
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var tint: Color? = nil
    var interactive: Bool = false

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        var glass: Glass = .regular
        if let tint {
            glass = glass.tint(tint)
        }
        if interactive {
            glass = glass.interactive()
        }
        return glass
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(glass, in: shape)
        } else {
            content
                .background(.ultraThickMaterial, in: shape)
                .overlay {
                    shape.strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                }
                .background {
                    if let tint {
                        shape.fill(tint)
                    }
                }
        }
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 20,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, tint: tint, interactive: interactive))
    }

    func veloraGlassCapsule(
        cornerRadius: CGFloat = 16,
        tint: Color? = nil
    ) -> some View {
        liquidGlass(cornerRadius: cornerRadius, tint: tint)
    }
}
