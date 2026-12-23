import SwiftUI
import UIKit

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

final class AdaptiveColorService {
    static let shared = AdaptiveColorService()

    private init() {}

    func palette(for imageURL: String?, fallback: VeloraPalette = .neutral) async -> VeloraPalette {
        guard let imageURL, let url = URL(string: imageURL) else { return fallback }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return palette(for: data, fallback: fallback)
        } catch {
            return fallback
        }
    }

    func palette(for data: Data, fallback: VeloraPalette = .neutral) -> VeloraPalette {
        guard let image = UIImage(data: data), let cgImage = image.cgImage else { return fallback }
        return analyze(cgImage: cgImage, fallback: fallback)
    }

    private func analyze(cgImage: CGImage, fallback: VeloraPalette) -> VeloraPalette {
        let width = 32
        let height = 32
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return fallback }
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        let drawn: Bool = pixels.withUnsafeMutableBytes { rawBuffer in
            guard let context = CGContext(
                data: rawBuffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo
            ) else { return false }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return fallback }

        var sumR = 0.0
        var sumG = 0.0
        var sumB = 0.0
        let count = width * height
        for i in 0..<count {
            sumR += Double(pixels[i * 4])
            sumG += Double(pixels[i * 4 + 1])
            sumB += Double(pixels[i * 4 + 2])
        }
        let r = sumR / Double(count) / 255.0
        let g = sumG / Double(count) / 255.0
        let b = sumB / Double(count) / 255.0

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
