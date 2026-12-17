import Foundation

/// Small validation helpers used by the login and sign-up screens. Swap in your own rules.
public enum CozyFormValidation {
    /// `name@domain.tld`: one "@", something on both sides, a dot in the domain, no spaces.
    public static func isValidEmail(_ text: String) -> Bool {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.contains(" ") else { return false }
        let parts = value.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty else { return false }
        let domain = parts[1]
        guard let dot = domain.lastIndex(of: "."),
              dot != domain.startIndex,
              domain.index(after: dot) != domain.endIndex else { return false }
        return true
    }

    public static func isValidPassword(_ text: String, minimumLength: Int = 6) -> Bool {
        text.count >= minimumLength
    }

    public static func isValidName(_ text: String) -> Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

/// XP and level-up arithmetic.
public enum CozyProgression {
    /// Adds `gain` XP. Whenever XP reaches `goal` the level goes up and the extra XP carries over.
    public static func apply(gain: Int, level: Int, xp: Int, goal: Int) -> (level: Int, xp: Int, levelsGained: Int) {
        guard gain > 0, goal > 0 else { return (level, xp, 0) }
        var newLevel = level
        var newXP = xp + gain
        var gained = 0
        while newXP >= goal {
            newXP -= goal
            newLevel += 1
            gained += 1
        }
        return (newLevel, newXP, gained)
    }

    /// Whole-number percentage, safe when `total` is 0.
    public static func percent(_ part: Int, of total: Int) -> Int {
        guard total > 0 else { return 0 }
        return Int((Double(part) / Double(total) * 100).rounded())
    }
}
