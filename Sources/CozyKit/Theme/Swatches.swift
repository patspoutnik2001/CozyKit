import SwiftUI

/// One pastel color from the big palette. Use it as a tone: `CozyButton("Hi", tone: .swatch(s))`.
public struct CozySwatch: Identifiable, Hashable {
    public var id: String { name }
    public let name: String
    public let hex: UInt32

    public init(name: String, hex: UInt32) {
        self.name = name
        self.hex = hex
    }

    /// The plain color.
    public var color: Color { Color(hex: hex) }

    /// This swatch as a tone, so every Cozy component can use it.
    public var tone: CozyTone { .swatch(self) }

    /// Full set of tone colors derived from the base color:
    /// a darker depth edge, a pastel tint, dark ink for text on the face and a readable accent.
    var toneColors: CozyToneColors {
        let base = CozyHSL(hex: hex)
        let depth = base.with(s: min(base.s + 0.05, 1), l: max(base.l - 0.15, 0.2))
        let ink = base.with(s: min(base.s, 0.55), l: 0.13)
        return CozyToneColors(
            face: color,
            depth: Color(hex: depth.hex),
            soft: Color(light: Color(hex: base.with(s: min(base.s, 0.9), l: 0.94).hex),
                        dark: Color(hex: base.with(s: base.s * 0.45, l: 0.22).hex)),
            onFace: Color(hex: ink.hex),
            accent: Color(light: Color(hex: base.with(s: base.s * 0.8, l: 0.36).hex),
                          dark: Color(hex: base.with(s: base.s, l: 0.8).hex)))
    }
}

public struct CozySwatchFamily: Identifiable, Hashable {
    public var id: String { name }
    public let name: String
    public let swatches: [CozySwatch]
}

/// The built-in pastel palette: 92 named colors in 15 families.
public enum CozySwatches {
    public static let families: [CozySwatchFamily] = CozySwatchData.families.map { family in
        CozySwatchFamily(
            name: family.0,
            swatches: family.1.map { CozySwatch(name: $0.0, hex: $0.1) })
    }

    public static let all: [CozySwatch] = families.flatMap { $0.swatches }

    /// Look a color up by name, e.g. `CozySwatches.named("Bubblegum Candy")`.
    public static func named(_ name: String) -> CozySwatch? {
        all.first { $0.name == name }
    }
}

public extension CozyTone {
    /// Use any color from the palette (or your own) as a tone.
    static func custom(hex: UInt32, name: String = "Custom") -> CozyTone {
        .swatch(CozySwatch(name: name, hex: hex))
    }
}

/// Tiny HSL helper (pure Swift, no UIKit) used to derive depth, ink and tints.
struct CozyHSL {
    var h: Double // 0...1
    var s: Double // 0...1
    var l: Double // 0...1

    init(h: Double, s: Double, l: Double) {
        self.h = h
        self.s = s
        self.l = l
    }

    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        let maxC = max(r, g, b)
        let minC = min(r, g, b)
        let delta = maxC - minC
        let light = (maxC + minC) / 2
        var hue = 0.0
        var sat = 0.0
        if delta > 0 {
            sat = delta / (1 - abs(2 * light - 1))
            if maxC == r {
                hue = ((g - b) / delta).truncatingRemainder(dividingBy: 6)
            } else if maxC == g {
                hue = (b - r) / delta + 2
            } else {
                hue = (r - g) / delta + 4
            }
            hue /= 6
            if hue < 0 { hue += 1 }
        }
        self.init(h: hue, s: sat, l: light)
    }

    func with(s: Double? = nil, l: Double? = nil) -> CozyHSL {
        CozyHSL(h: h, s: min(max(s ?? self.s, 0), 1), l: min(max(l ?? self.l, 0), 1))
    }

    var hex: UInt32 {
        let c = (1 - abs(2 * l - 1)) * s
        let hp = h * 6
        let x = c * (1 - abs(hp.truncatingRemainder(dividingBy: 2) - 1))
        var r = 0.0, g = 0.0, b = 0.0
        switch hp {
        case 0..<1: (r, g, b) = (c, x, 0)
        case 1..<2: (r, g, b) = (x, c, 0)
        case 2..<3: (r, g, b) = (0, c, x)
        case 3..<4: (r, g, b) = (0, x, c)
        case 4..<5: (r, g, b) = (x, 0, c)
        default: (r, g, b) = (c, 0, x)
        }
        let m = l - c / 2
        func byte(_ v: Double) -> UInt32 { UInt32(min(max(((v + m) * 255).rounded(), 0), 255)) }
        return (byte(r) << 16) | (byte(g) << 8) | byte(b)
    }
}
