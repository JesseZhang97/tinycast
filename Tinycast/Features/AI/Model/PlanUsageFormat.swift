import Foundation

enum PlanUsageFormat {
    /// "3d 1h", "2h 14m"; never "0m", since a reset under a minute away is still ahead.
    static func duration(_ interval: TimeInterval, locale: Locale) -> String {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26 else {
            return legacyDuration(interval)
        }
        let style = Duration.UnitsFormatStyle(
            allowedUnits: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 2,
            fractionalPart: .hide(rounded: .down)
        )
        .locale(locale)
        return Duration.seconds(max(Int(interval), 60)).formatted(style)
    }

    static func resetTime(_ date: Date, now: Date, calendar: Calendar, locale: Locale) -> String {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26 else {
            return legacyResetTime(date, now: now, calendar: calendar, locale: locale)
        }
        let style = Date.FormatStyle(
            date: .omitted, time: .omitted, locale: locale, calendar: calendar,
            timeZone: calendar.timeZone)
        if calendar.isDate(date, inSameDayAs: now) {
            return date.formatted(style.hour().minute())
        }
        if date.timeIntervalSince(now) < PlanUsage.week {
            return date.formatted(style.weekday(.abbreviated).hour().minute())
        }
        return date.formatted(style.day().month(.abbreviated))
    }

    static func percent(_ value: Double, locale: Locale) -> String {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26 else {
            return "\(Int(value.rounded(.toNearestOrAwayFromZero)))%"
        }
        return (value / 100).formatted(.percent.precision(.fractionLength(0)).locale(locale))
    }

    /// macOS 15's narrow duration style is not the two-unit "3d 1h" form the menu shows.
    private static func legacyDuration(_ interval: TimeInterval) -> String {
        let seconds = max(Int(interval), 60)
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        let minutes = (seconds % 3_600) / 60
        var parts: [String] = []
        if days > 0 { parts.append("\(days)d") }
        if hours > 0, parts.count < 2 { parts.append("\(hours)h") }
        if minutes > 0, parts.count < 2 { parts.append("\(minutes)m") }
        if parts.isEmpty { parts.append("1m") }
        return parts.joined(separator: " ")
    }

    /// Templates, so Sequoia does not insert the comma its format style puts before the time.
    private static func legacyResetTime(
        _ date: Date, now: Date, calendar: Calendar, locale: Locale
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        if calendar.isDate(date, inSameDayAs: now) {
            formatter.dateFormat = "h:mm a"
        } else if date.timeIntervalSince(now) < PlanUsage.week {
            formatter.dateFormat = "EEE h:mm a"
        } else {
            formatter.dateFormat = "MMM d"
        }
        return formatter.string(from: date)
    }
}
