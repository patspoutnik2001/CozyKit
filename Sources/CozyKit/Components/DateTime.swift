import SwiftUI

/// Which parts of a date the user can pick.
public struct CozyDateComponents: OptionSet {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let date = CozyDateComponents(rawValue: 1)
    public static let time = CozyDateComponents(rawValue: 2)
    public static let dateAndTime: CozyDateComponents = [.date, .time]
}

// MARK: - Small round chevron button used by calendar and time picker

private struct CozyChevronButton: View {
    @Environment(\.cozyTheme) private var theme

    let systemImage: String
    let label: LocalizedStringKey
    let size: CGFloat
    let action: () -> Void

    var body: some View {
        let p = theme.palette
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.42, weight: .heavy, design: .rounded))
                .foregroundColor(p.textSecondary)
                .frame(width: size, height: size)
        }
        .buttonStyle(CozyCircleButtonStyle(face: p.surfaceAlt, edge: p.borderDepth, depth: 3))
        .accessibilityLabel(label)
    }
}

// MARK: - Calendar

/// A month calendar in the Cozy style. Picking a day keeps the time of day of `selection`.
public struct CozyCalendar: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.calendar) private var calendar

    @Binding private var selection: Date
    @State private var displayedMonth: Date
    @State private var slidesForward = true

    private let tone: CozyTone
    private let range: ClosedRange<Date>?

    public init(selection: Binding<Date>, tone: CozyTone = .matcha, in range: ClosedRange<Date>? = nil) {
        self._selection = selection
        self._displayedMonth = State(initialValue: selection.wrappedValue)
        self.tone = tone
        self.range = range
    }

    public var body: some View {
        let p = theme.palette
        return CozyCard {
            VStack(spacing: 14) {
                header
                weekdayRow
                ZStack {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                        ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                            if let day {
                                dayCell(day)
                            } else {
                                Color.clear.frame(height: 42)
                            }
                        }
                    }
                    .id(monthStart)
                    .transition(.asymmetric(
                        insertion: .move(edge: slidesForward ? .trailing : .leading).combined(with: .opacity),
                        removal: .move(edge: slidesForward ? .leading : .trailing).combined(with: .opacity)))
                }
                .clipped()
            }
        }
        .foregroundColor(p.textPrimary)
        .onChange(of: selection) { newValue in
            if !calendar.isDate(newValue, equalTo: displayedMonth, toGranularity: .month) {
                displayedMonth = newValue
            }
        }
    }

    // MARK: header

    private var header: some View {
        HStack {
            CozyChevronButton(systemImage: "chevron.left", label: "Previous month", size: 38) {
                changeMonth(by: -1)
            }
            .disabled(!canChange(by: -1))
            .opacity(canChange(by: -1) ? 1 : 0.4)

            Spacer()
            Text(monthStart.formatted(.dateTime.month(.wide).year()))
                .font(CozyFont.title)
                .contentTransition(.opacity)
                .accessibilityAddTraits(.isHeader)
            Spacer()

            CozyChevronButton(systemImage: "chevron.right", label: "Next month", size: 38) {
                changeMonth(by: 1)
            }
            .disabled(!canChange(by: 1))
            .opacity(canChange(by: 1) ? 1 : 0.4)
        }
    }

    private var weekdayRow: some View {
        let symbols = weekdaySymbols
        return HStack(spacing: 4) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(CozyFont.caption.weight(.heavy))
                    .foregroundColor(theme.palette.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: day cell

    private func dayCell(_ day: Date) -> some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let isSelected = calendar.isDate(day, inSameDayAs: selection)
        let isToday = calendar.isDateInToday(day)
        let enabled = isEnabled(day)
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let number = calendar.component(.day, from: day)

        return Button {
            select(day)
        } label: {
            Text("\(number)")
                .font(CozyFont.headline)
                .foregroundColor(isSelected ? colors.onFace : (isToday ? colors.accent : p.textPrimary))
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(shape.fill(isSelected ? colors.face : Color.clear))
                .overlay(shape.strokeBorder(isToday && !isSelected ? colors.face : Color.clear, lineWidth: 2))
                .background(shape.fill(isSelected ? colors.depth : Color.clear).offset(y: 3))
                .padding(.bottom, 3)
                .scaleEffect(isSelected ? 1.06 : 1)
                .animation(CozyMotion.pop, value: isSelected)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
        .accessibilityLabel(Text(day.formatted(date: .complete, time: .omitted)))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: calendar math

    private var monthStart: Date {
        calendar.dateInterval(of: .month, for: displayedMonth)?.start ?? displayedMonth
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let shift = calendar.firstWeekday - 1
        guard shift > 0, shift < symbols.count else { return symbols }
        return Array(symbols[shift...] + symbols[..<shift])
    }

    /// Every cell of the grid: leading blanks, then each day of the month.
    private var days: [Date?] {
        let start = monthStart
        guard let dayRange = calendar.range(of: .day, in: .month, for: start) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        var cells: [Date?] = Array(repeating: nil, count: leading)
        for day in dayRange {
            cells.append(calendar.date(byAdding: .day, value: day - 1, to: start))
        }
        return cells
    }

    private func isEnabled(_ day: Date) -> Bool {
        guard let range else { return true }
        let start = calendar.startOfDay(for: day)
        return start >= calendar.startOfDay(for: range.lowerBound)
            && start <= calendar.startOfDay(for: range.upperBound)
    }

    private func canChange(by months: Int) -> Bool {
        guard let range else { return true }
        guard let target = calendar.date(byAdding: .month, value: months, to: monthStart),
              let targetInterval = calendar.dateInterval(of: .month, for: target) else { return false }
        return targetInterval.end > range.lowerBound && targetInterval.start <= range.upperBound
    }

    private func changeMonth(by months: Int) {
        guard let target = calendar.date(byAdding: .month, value: months, to: monthStart) else { return }
        slidesForward = months > 0
        withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { displayedMonth = target }
        CozyHaptics.tap()
    }

    private func select(_ day: Date) {
        let time = calendar.dateComponents([.hour, .minute, .second], from: selection)
        var parts = calendar.dateComponents([.year, .month, .day], from: day)
        parts.hour = time.hour
        parts.minute = time.minute
        parts.second = time.second
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            selection = calendar.date(from: parts) ?? day
        }
        CozyHaptics.tap()
    }
}

// MARK: - Time picker

/// Chunky hour / minute picker with up and down buttons (and AM / PM when the locale uses it).
public struct CozyTimePicker: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    @Binding private var selection: Date

    private let tone: CozyTone
    private let minuteInterval: Int
    private let force24Hour: Bool?

    /// - Parameters:
    ///   - minuteInterval: step for the minute buttons (1, 5, 10, 15...).
    ///   - use24Hour: `nil` follows the user's region setting.
    public init(selection: Binding<Date>, tone: CozyTone = .blueberry,
                minuteInterval: Int = 5, use24Hour: Bool? = nil) {
        self._selection = selection
        self.tone = tone
        self.minuteInterval = max(1, min(minuteInterval, 30))
        self.force24Hour = use24Hour
    }

    private var uses24Hour: Bool {
        if let force24Hour { return force24Hour }
        let format = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? ""
        return !format.contains("a")
    }

    private var hour24: Int { calendar.component(.hour, from: selection) }
    private var minute: Int { calendar.component(.minute, from: selection) }
    private var isPM: Bool { hour24 >= 12 }

    private var displayedHour: Int {
        if uses24Hour { return hour24 }
        let h = hour24 % 12
        return h == 0 ? 12 : h
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 10) {
            column(title: "Hours", value: displayedHour,
                   up: { setTime(hour: hour24 + 1) },
                   down: { setTime(hour: hour24 - 1) })

            Text(":")
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.textSecondary)
                .padding(.bottom, 4)

            column(title: "Minutes", value: minute,
                   up: { setTime(minute: minute + minuteInterval) },
                   down: { setTime(minute: minute - minuteInterval) })

            if !uses24Hour {
                periodToggle.padding(.leading, 6)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func column(title: LocalizedStringKey, value: Int,
                        up: @escaping () -> Void, down: @escaping () -> Void) -> some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return VStack(spacing: 8) {
            CozyChevronButton(systemImage: "chevron.up", label: "Increase", size: 34, action: up)
            Text(String(format: "%02d", value))
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(colors.accent)
                .frame(width: 84, height: 68)
                .background(shape.fill(colors.soft))
                .overlay(shape.strokeBorder(colors.face, lineWidth: 2))
                .background(shape.fill(colors.depth).offset(y: 4))
                .contentTransition(.numericText())
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: value)
                .padding(.bottom, 4)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(title))
                .accessibilityValue(Text("\(value)"))
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: up()
                    case .decrement: down()
                    @unknown default: break
                    }
                }
            CozyChevronButton(systemImage: "chevron.down", label: "Decrease", size: 34, action: down)
        }
    }

    private var periodToggle: some View {
        let p = theme.palette
        let colors = p.tone(tone)
        return VStack(spacing: 8) {
            ForEach([false, true], id: \.self) { pm in
                let selected = isPM == pm
                let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
                Button {
                    setPeriod(pm: pm)
                } label: {
                    Text(pm ? "PM" : "AM")
                        .font(CozyFont.buttonSmall)
                        .foregroundColor(selected ? colors.onFace : p.textSecondary)
                        .frame(width: 56, height: 40)
                        .background(shape.fill(selected ? colors.face : p.surfaceAlt))
                        .background(shape.fill(selected ? colors.depth : p.borderDepth).offset(y: 3))
                        .padding(.bottom, 3)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private func setTime(hour: Int? = nil, minute: Int? = nil) {
        var parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: selection)
        if let hour { parts.hour = ((hour % 24) + 24) % 24 }
        if let minute { parts.minute = ((minute % 60) + 60) % 60 }
        parts.second = 0
        if let date = calendar.date(from: parts) {
            selection = date
            CozyHaptics.tap()
        }
    }

    private func setPeriod(pm: Bool) {
        guard pm != isPM else { return }
        setTime(hour: (hour24 % 12) + (pm ? 12 : 0))
    }
}

// MARK: - Date + time together

/// Calendar plus time picker in one view. Choose with `components`.
public struct CozyDateTimePicker: View {
    @Environment(\.cozyTheme) private var theme

    @Binding private var selection: Date

    private let components: CozyDateComponents
    private let tone: CozyTone
    private let range: ClosedRange<Date>?
    private let minuteInterval: Int

    public init(selection: Binding<Date>, components: CozyDateComponents = .dateAndTime,
                tone: CozyTone = .matcha, in range: ClosedRange<Date>? = nil, minuteInterval: Int = 5) {
        self._selection = selection
        self.components = components
        self.tone = tone
        self.range = range
        self.minuteInterval = minuteInterval
    }

    public var body: some View {
        VStack(spacing: 14) {
            if components.contains(.date) {
                CozyCalendar(selection: $selection, tone: tone, in: range)
            }
            if components.contains(.time) {
                CozyCard {
                    VStack(spacing: 10) {
                        HStack {
                            Label("Time", systemImage: "clock.fill")
                                .font(CozyFont.headline)
                                .foregroundColor(theme.palette.textPrimary)
                            Spacer(minLength: 0)
                        }
                        CozyTimePicker(selection: $selection, tone: .blueberry, minuteInterval: minuteInterval)
                    }
                }
            }
        }
    }
}

// MARK: - Tappable field that opens the picker in a sheet

/// Looks like a text field, shows the chosen date, opens a sheet with the picker.
public struct CozyDateField: View {
    @Environment(\.cozyTheme) private var theme
    @State private var isPresented = false

    private let title: LocalizedStringKey
    @Binding private var selection: Date
    private let components: CozyDateComponents
    private let tone: CozyTone
    private let range: ClosedRange<Date>?

    public init(_ title: LocalizedStringKey, selection: Binding<Date>,
                components: CozyDateComponents = .date, tone: CozyTone = .matcha,
                in range: ClosedRange<Date>? = nil) {
        self.title = title
        self._selection = selection
        self.components = components
        self.tone = tone
        self.range = range
    }

    private var iconName: String {
        components == .time ? "clock.fill" : "calendar"
    }

    private var valueText: String {
        selection.formatted(date: components.contains(.date) ? .abbreviated : .omitted,
                            time: components.contains(.time) ? .shortened : .omitted)
    }

    public var body: some View {
        let p = theme.palette
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return Button {
            isPresented = true
            CozyHaptics.tap()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundColor(p.tone(tone).accent)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                    Text(valueText)
                        .font(CozyFont.headline)
                        .foregroundColor(p.textPrimary)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(p.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(shape.fill(p.surfaceAlt))
            .overlay(shape.strokeBorder(p.border, lineWidth: 2))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .sheet(isPresented: $isPresented) {
            sheet
        }
    }

    private var sheet: some View {
        VStack(spacing: 0) {
            ScrollView {
                CozyDateTimePicker(selection: $selection, components: components, tone: tone, in: range)
                    .padding(20)
            }
            CozyButton("Done", tone: tone) { isPresented = false }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 12)
        }
        .cozyScreenBackground()
        .environment(\.cozyTheme, theme)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
