import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public extension Color {
    /// `Color(hex: 0xFFAA33)`
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    /// A color that switches automatically between light and dark mode.
    init(light: Color, dark: Color) {
        #if canImport(UIKit)
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #else
        self = light
        #endif
    }
}

/// The "paint pots" of the design system. Every colorful component takes a tone.
public enum CozyTone: CaseIterable, Hashable {
    case matcha, blueberry, peach, sunny, berry, lavender, neutral
    /// Any color from `CozySwatches` (or your own via `CozyTone.custom(hex:)`).
    case swatch(CozySwatch)

    /// The seven built-in tones. Use `CozySwatches.all` for the big pastel palette.
    public static var allCases: [CozyTone] {
        [.matcha, .blueberry, .peach, .sunny, .berry, .lavender, .neutral]
    }

    public var displayName: String {
        switch self {
        case .matcha: return "Matcha"
        case .blueberry: return "Blueberry"
        case .peach: return "Peach"
        case .sunny: return "Sunny"
        case .berry: return "Berry"
        case .lavender: return "Lavender"
        case .neutral: return "Neutral"
        case .swatch(let swatch): return swatch.name
        }
    }
}

/// The colors that belong to one tone.
public struct CozyToneColors {
    /// Bright flat top surface of a button / bar / tile.
    public var face: Color
    /// Darker "thickness" edge under tactile controls.
    public var depth: Color
    /// Pastel tint for backgrounds (cards, selected states, banners).
    public var soft: Color
    /// Text/icon color that sits ON the face (dark ink for contrast).
    public var onFace: Color
    /// Text/icon color that sits on the screen background (adapts to dark mode).
    public var accent: Color

    public init(face: Color, depth: Color, soft: Color, onFace: Color, accent: Color) {
        self.face = face
        self.depth = depth
        self.soft = soft
        self.onFace = onFace
        self.accent = accent
    }
}

public struct CozyPalette {
    public var background: Color
    public var surface: Color
    public var surfaceAlt: Color
    public var border: Color
    public var borderDepth: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var tones: [CozyTone: CozyToneColors]

    public init(background: Color, surface: Color, surfaceAlt: Color, border: Color,
                borderDepth: Color, textPrimary: Color, textSecondary: Color,
                tones: [CozyTone: CozyToneColors]) {
        self.background = background
        self.surface = surface
        self.surfaceAlt = surfaceAlt
        self.border = border
        self.borderDepth = borderDepth
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.tones = tones
    }

    public func tone(_ tone: CozyTone) -> CozyToneColors {
        if case .swatch(let swatch) = tone { return swatch.toneColors }
        return tones[tone] ?? tones[.neutral]!
    }

    /// Colors used for any disabled / locked tactile control.
    public var disabled: CozyToneColors {
        CozyToneColors(face: border, depth: borderDepth, soft: surfaceAlt,
                       onFace: textSecondary, accent: textSecondary)
    }

    /// The default "Cozy Pastel" palette: warm cream, bright flat pastels, plum ink.
    public static let cozy: CozyPalette = {
        func c(_ light: UInt32, _ dark: UInt32) -> Color {
            Color(light: Color(hex: light), dark: Color(hex: dark))
        }
        let textSecondary = c(0x8D8095, 0xB5A9BE)
        return CozyPalette(
            background: c(0xFFF8EE, 0x2B2433),
            surface: c(0xFFFFFF, 0x383041),
            surfaceAlt: c(0xF6EEE2, 0x443B4F),
            border: c(0xEADFCF, 0x51485D),
            borderDepth: c(0xDDD0BC, 0x3A3245),
            textPrimary: c(0x4B3F52, 0xF6EFF8),
            textSecondary: textSecondary,
            tones: [
                .matcha: CozyToneColors(
                    face: Color(hex: 0x7BCB8F), depth: Color(hex: 0x56A56B),
                    soft: c(0xE4F6E8, 0x2F4A38), onFace: Color(hex: 0x1E4D2E),
                    accent: c(0x3C9457, 0x8EDBA2)),
                .blueberry: CozyToneColors(
                    face: Color(hex: 0x86AEF5), depth: Color(hex: 0x5F88D6),
                    soft: c(0xE5EEFF, 0x2E3B58), onFace: Color(hex: 0x1E3A74),
                    accent: c(0x3F6FCB, 0x9DBBF8)),
                .peach: CozyToneColors(
                    face: Color(hex: 0xFFAE86), depth: Color(hex: 0xE98B60),
                    soft: c(0xFFEADF, 0x56392F), onFace: Color(hex: 0x6A2E12),
                    accent: c(0xD0693A, 0xFFB896)),
                .sunny: CozyToneColors(
                    face: Color(hex: 0xFFD56A), depth: Color(hex: 0xE9B33C),
                    soft: c(0xFFF4D0, 0x57492A), onFace: Color(hex: 0x5A4310),
                    accent: c(0xB98308, 0xFFDD85)),
                .berry: CozyToneColors(
                    face: Color(hex: 0xF47C95), depth: Color(hex: 0xD25873),
                    soft: c(0xFFE3E9, 0x573039), onFace: Color(hex: 0x6B1F33),
                    accent: c(0xCC4465, 0xF79AAF)),
                .lavender: CozyToneColors(
                    face: Color(hex: 0xBBA6F0), depth: Color(hex: 0x9983D3),
                    soft: c(0xEFE9FF, 0x403858), onFace: Color(hex: 0x3D2A75),
                    accent: c(0x7B63C4, 0xC9B9F5)),
                .neutral: CozyToneColors(
                    face: c(0xF1E8DA, 0x4A4156), depth: c(0xDCCFBC, 0x372F42),
                    soft: c(0xFFFFFF, 0x383041), onFace: c(0x4B3F52, 0xF6EFF8),
                    accent: textSecondary)
            ])
    }()
}
