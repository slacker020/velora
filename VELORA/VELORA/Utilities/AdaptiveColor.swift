import SwiftUI
import CoreImage

struct VeloraPalette {
    var dominant: Color
    var secondary: Color
    var accent: Color
    var background: LinearGradient
    var glassTint: Color
    var textPrimary: Color
    var textSecondary: Color

    static var neutral: VeloraPalette {
        VeloraPalette(
            dominant: Color(red: 0.12, green: 0.22, blue: 0.38),
            secondary: Color(red: 0.30, green: 0.45, blue: 0.65),
            accent: Color(red: 0.42, green: 0.72, blue: 0.92),
            background: LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.05, blue: 0.12),
                    Color(red: 0.06, green: 0.12, blue: 0.24),
                    Color(red: 0.12, green: 0.22, blue: 0.38)
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            glassTint: Color.white.opacity(0.08),
            textPrimary: .white,
            textSecondary: Color.white.opacity(0.65)
        )
    }
}

@MainActor
class AdaptiveColorService {
    static let shared = AdaptiveColorService()

    init() {}

    func palette(for imageURL: String?, fallback: VeloraPalette = .neutral) async -> VeloraPalette {
        guard let imageURL, let url = URL(string: imageURL) else { return fallback }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data), let cgImage = image.cgImage else { return fallback }
            return analyze(cgImage: cgImage, fallback: fallback)
        } catch {
            return fallback
        }
    }

    func palette(for data: Data, fallback: VeloraPalette = .neutral) -> VeloraPalette {
        guard let image = UIImage(data: data), let cgImage = image.cgImage else { return fallback }
        return analyze(cgImage: cgImage, fallback: fallback)
    }

    private func analyze(cgImage: CGImage, fallback: VeloraPalette) -> VeloraPalette {
        let width = Int(cgImage.width)
        let height = Int(cgImage.height)
        guard width > 0, height > 0 else { return fallback }

        let buffer = UnsafeMutablePointer<CGFloat>.allocate(capacity: width * height * 4)
        defer { buffer.deallocate() }

        let context = CGBitmapContext(
            data: UnsafeMutableRawPointer(buffer).bindMemory(to: CGFloat.self),
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4 * MemoryLayout<CGFloat>.stride,
            space: CGColorSpace(nonIndexed: .sRGB),
            bitmapInfo: []
        )!
        context.draw(cgImage, in: CGRect(origin: .zero, size: CGSize(width: width, height: height)))
        let data = UnsafeMutableRawPointer(buffer).bindMemory(to: CGFloat.self)

        let stepX = max(1, width / 8)
        let stepY = max(1, height / 8)
        var sumR: Double = 0, sumG: Double = 0, sumB: Double = 0
        var count = 0
        for y in stride(from: 0, to: height, by: stepY) {
            for x in stride(from: 0, to: width, by: stepX) {
                let index = ((y * width) + x) * 4
                sumR += Double(data[index])
                sumG += Double(data[index + 1])
                sumB += Double(data[index + 2])
                count += 1
            }
        }
        guard count > 0 else { return fallback }
        let r = sumR / Double(count)
        let g = sumG / Double(count)
        let b = sumB / Double(count)

        let dominant = Color(red: r * 0.35 + 0.03, green: g * 0.35 + 0.03, blue: b * 0.35 + 0.03)
        let secondary = Color(red: r * 0.25 + 0.05, green: g * 0.25 + 0.05, blue: b * 0.25 + 0.05)
        let accent = Color(red: r * 0.4 + 0.1, green: g * 0.4 + 0.15, blue: b * 0.4 + 0.25)
        return VeloraPalette(
            dominant: dominant,
            secondary: secondary,
            accent: accent,
            background: LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.04, blue: 0.09),
                    secondary,
                    dominant,
                    accent.opacity(0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            glassTint: Color(white: 0.08),
            textPrimary: .white,
            textSecondary: Color.white.opacity(0.65)
        )
    }
}
