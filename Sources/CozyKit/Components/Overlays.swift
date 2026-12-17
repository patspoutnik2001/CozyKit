import SwiftUI

// MARK: - Dialog

private struct CozyDialogModifier: ViewModifier {
    @Environment(\.cozyTheme) private var theme

    @Binding var isPresented: Bool
    let mood: MochiMood
    let title: String
    let message: String
    let confirmTitle: LocalizedStringKey
    let confirmTone: CozyTone
    let cancelTitle: LocalizedStringKey?
    let onConfirm: (() -> Void)?
    let onCancel: (() -> Void)?

    func body(content: Content) -> some View {
        content.overlay {
            ZStack {
                if isPresented {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture { dismiss(.outside) }
                        .transition(.opacity)
                        .accessibilityHidden(true)

                    dialog
                        .padding(.horizontal, 32)
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                }
            }
            .animation(CozyMotion.pop, value: isPresented)
        }
    }

    private var dialog: some View {
        let p = theme.palette
        let shape = RoundedRectangle(cornerRadius: theme.radius.large, style: .continuous)

        return VStack(spacing: 12) {
            MochiView(mood: mood, size: 96)
            Text(title)
                .font(CozyFont.title)
                .foregroundColor(p.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(CozyFont.body)
                .foregroundColor(p.textSecondary)
                .multilineTextAlignment(.center)
            VStack(spacing: 6) {
                CozyButton(confirmTitle, tone: confirmTone) { dismiss(.confirm) }
                if let cancelTitle {
                    CozyButton(cancelTitle, tone: .neutral, variant: .outline) { dismiss(.cancel) }
                }
            }
            .padding(.top, 8)
        }
        .padding(24)
        .frame(maxWidth: 340)
        .background(shape.fill(p.surface))
        .overlay(shape.strokeBorder(p.border, lineWidth: 2))
        .background(shape.fill(p.borderDepth).offset(y: 5))
        .padding(.bottom, 5)
        .accessibilityAddTraits(.isModal)
    }

    private enum Choice { case confirm, cancel, outside }

    private func dismiss(_ choice: Choice) {
        isPresented = false
        switch choice {
        case .confirm: onConfirm?()
        case .cancel: onCancel?()
        case .outside: break   // tapping the dimmed background just closes the dialog
        }
    }
}

// MARK: - Bottom sheet

/// Top corners rounded, bottom edge open (so it can be stroked without a bottom line).
struct CozyTopRoundedShape: Shape {
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = min(radius, rect.width / 2, rect.height)
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addRelativeArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r,
                         startAngle: .degrees(180), delta: .degrees(90))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addRelativeArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r,
                         startAngle: .degrees(270), delta: .degrees(90))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return p
    }
}

private struct CozyBottomSheetModifier<SheetContent: View>: ViewModifier {
    @Environment(\.cozyTheme) private var theme
    @State private var drag: CGFloat = 0

    @Binding var isPresented: Bool
    let title: String?
    let sheetContent: SheetContent

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            ZStack(alignment: .bottom) {
                if isPresented {
                    Color.black.opacity(0.45 * (1 - Double(min(drag / 400, 1))))
                        .ignoresSafeArea()
                        .onTapGesture { close() }
                        .transition(.opacity)
                        .accessibilityHidden(true)

                    sheet
                        .transition(.move(edge: .bottom))
                }
            }
            .animation(CozyMotion.gentle, value: isPresented)
        }
        .onChange(of: isPresented) { presented in
            if !presented {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { drag = 0 }
            }
        }
    }

    private var sheet: some View {
        let p = theme.palette
        let shape = CozyTopRoundedShape(radius: 28)

        return VStack(spacing: 14) {
            Capsule()
                .fill(p.border)
                .frame(width: 44, height: 5)
                .padding(.top, 10)
            if let title {
                Text(title)
                    .font(CozyFont.title)
                    .foregroundColor(p.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
            }
            sheetContent
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(shape.fill(p.surface).ignoresSafeArea(edges: .bottom))
        .overlay(shape.stroke(p.border, lineWidth: 2))
        .offset(y: drag)
        .gesture(
            DragGesture()
                .onChanged { value in
                    drag = max(0, value.translation.height)
                }
                .onEnded { value in
                    if value.translation.height > 110 || value.predictedEndTranslation.height > 260 {
                        close()
                    } else {
                        withAnimation(CozyMotion.snappy) { drag = 0 }
                    }
                }
        )
        .accessibilityAddTraits(.isModal)
    }

    private func close() {
        isPresented = false
    }
}

// MARK: - Public API

public extension View {
    /// A friendly popup with Mochi, a title, a message and one or two buttons.
    ///
    /// ```swift
    /// .cozyDialog(isPresented: $showQuit, mood: .sad, title: "Leave lesson?",
    ///             message: "You will lose your progress.", confirmTitle: "Keep going",
    ///             cancelTitle: "Quit")
    /// ```
    func cozyDialog(isPresented: Binding<Bool>,
                    mood: MochiMood = .thinking,
                    title: String,
                    message: String,
                    confirmTitle: LocalizedStringKey = "OK",
                    confirmTone: CozyTone = .matcha,
                    cancelTitle: LocalizedStringKey? = nil,
                    onConfirm: (() -> Void)? = nil,
                    onCancel: (() -> Void)? = nil) -> some View {
        modifier(CozyDialogModifier(isPresented: isPresented, mood: mood, title: title,
                                    message: message, confirmTitle: confirmTitle,
                                    confirmTone: confirmTone, cancelTitle: cancelTitle,
                                    onConfirm: onConfirm, onCancel: onCancel))
    }

    /// A bottom sheet with a grabber that can be dragged down to dismiss.
    func cozyBottomSheet<Sheet: View>(isPresented: Binding<Bool>, title: String? = nil,
                                      @ViewBuilder content: () -> Sheet) -> some View {
        modifier(CozyBottomSheetModifier(isPresented: isPresented, title: title,
                                         sheetContent: content()))
    }
}
