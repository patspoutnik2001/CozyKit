import SwiftUI

/// The two halves of a heart that fly apart and fall.
struct CozyBrokenHeart: View {
    let color: Color
    let size: CGFloat

    @State private var go = false

    var body: some View {
        ZStack {
            half(leading: true)
                .offset(x: go ? -size * 0.45 : 0, y: go ? size * 1.1 : 0)
                .rotationEffect(.degrees(go ? -50 : 0))
                .opacity(go ? 0 : 1)
            half(leading: false)
                .offset(x: go ? size * 0.45 : 0, y: go ? size * 1.1 : 0)
                .rotationEffect(.degrees(go ? 50 : 0))
                .opacity(go ? 0 : 1)
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeIn(duration: 0.7)) { go = true }
        }
    }

    private func half(leading: Bool) -> some View {
        Image(systemName: "heart.fill")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundColor(color)
            .mask(alignment: leading ? .leading : .trailing) {
                Rectangle().frame(width: size * 0.5)
            }
    }
}

/// A row of hearts (lives). When `hearts` goes down, the lost heart breaks in two, the row
/// shakes and an error haptic plays. When it goes up, the new heart pops.
public struct CozyHeartsView: View {
    @Environment(\.cozyTheme) private var theme

    @State private var lastCount: Int
    @State private var breaking: Set<Int> = []
    @State private var shake = false

    private let hearts: Int
    private let maxHearts: Int
    private let size: CGFloat

    public init(hearts: Int, maxHearts: Int = 5, size: CGFloat = 30) {
        self.hearts = hearts
        self.maxHearts = max(maxHearts, 1)
        self.size = size
        self._lastCount = State(initialValue: hearts)
    }

    public var body: some View {
        let p = theme.palette
        let berry = p.tone(.berry)

        return HStack(spacing: size * 0.2) {
            ForEach(0..<maxHearts, id: \.self) { index in
                let filled = index < hearts
                ZStack {
                    Image(systemName: "heart.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                        .foregroundColor(filled ? berry.face : p.border)
                        .cozyPop(trigger: filled, amount: 1.3)
                    if breaking.contains(index) {
                        CozyBrokenHeart(color: berry.face, size: size)
                    }
                }
                .frame(width: size, height: size)
            }
        }
        .cozyShake(when: shake)
        .onChange(of: hearts) { newValue in
            if newValue < lastCount {
                let lower = min(max(newValue, 0), maxHearts)
                let upper = min(lastCount, maxHearts)
                breaking = Set(lower..<max(lower, upper))
                shake = true
                CozyHaptics.error()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    breaking = []
                    shake = false
                }
            }
            lastCount = newValue
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Hearts"))
        .accessibilityValue(Text("\(hearts) of \(maxHearts)"))
    }
}
