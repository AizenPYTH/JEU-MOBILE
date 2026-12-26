#if os(iOS)
import CaseEngine

/// Dates and durations as the seized phone displays them: a French phone, or an American one when the
/// game is in English (month first; times stay on 24 hours, as in the messages).
enum PhoneFormat {
    private static let english = L10n.english
    private static let weekdays = english
        ? ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
        : ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"]
    private static let months = english
        ? ["January", "February", "March", "April", "May", "June", "July", "August",
           "September", "October", "November", "December"]
        : ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
           "septembre", "octobre", "novembre", "décembre"]
    private static let shortMonths = english
        ? ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        : ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août",
           "sept.", "oct.", "nov.", "déc."]
    private static let today = english ? "Today" : "Aujourd'hui"
    private static let yesterday = english ? "Yesterday" : "Hier"

    /// "SAM" / "SAT"
    static func weekdayShort(_ m: Moment) -> String { String(weekdays[m.weekday - 1].prefix(3)).uppercased() }

    /// "SAM. 19 SEPT." / "SAT, SEP 19" — date separators (mono 11, caps).
    static func separatorCaps(_ m: Moment) -> String { shortWeekdayAndDay(m).uppercased() }

    /// "Septembre 2026" / "September 2026"
    static func monthYear(_ m: Moment) -> String {
        let name = months[m.month - 1]
        return name.prefix(1).uppercased() + name.dropFirst() + " \(m.year)"
    }

    /// Weekday initials of a month grid, Monday first.
    static let weekdayInitials = english ? ["M", "T", "W", "T", "F", "S", "S"] : ["L", "M", "M", "J", "V", "S", "D"]

    /// "22:17"
    static func time(_ m: Moment) -> String { m.clockText }

    /// "samedi 12 septembre" / "Saturday, September 12"
    static func longDay(_ m: Moment) -> String {
        let weekday = weekdays[m.weekday - 1], month = months[m.month - 1]
        return english ? "\(weekday), \(month) \(m.day)" : "\(weekday) \(m.day) \(month)"
    }

    /// "Samedi 12 septembre"
    static func longDayCapitalized(_ m: Moment) -> String {
        let s = longDay(m)
        return s.prefix(1).uppercased() + s.dropFirst()
    }

    /// "SAM. 12.09" / "SAT 09/12" (case files, reports).
    static func shortWeekdayDot(_ m: Moment) -> String {
        english ? "\(weekdayShort(m)) \(pad(m.month))/\(pad(m.day))" : "\(weekdayShort(m)). \(pad(m.day)).\(pad(m.month))"
    }

    /// "12.09.2026" / "09/12/2026"
    static func dotted(_ m: Moment) -> String { english ? slashed(m) : "\(pad(m.day)).\(pad(m.month)).\(m.year)" }

    /// "12 sept." / "Sep 12"
    static func shortDay(_ m: Moment) -> String {
        let month = shortMonths[m.month - 1]
        return english ? "\(month) \(m.day)" : "\(m.day) \(month)"
    }

    /// "12 sept. à 22:17" / "Sep 12 at 22:17"
    static func dayAndTime(_ m: Moment) -> String { "\(shortDay(m)) \(english ? "at" : "à") \(m.clockText)" }

    /// List style, relative to the phone's current time: "22:17" today, "Hier", "samedi", "12/08/2026".
    static func relative(_ m: Moment, now: Moment) -> String {
        let days = now.dayNumber - m.dayNumber
        switch days {
        case 0: return m.clockText
        case 1: return yesterday
        case 2...6: return weekdays[m.weekday - 1]
        default: return slashed(m)
        }
    }

    /// Day column of a list whose time is shown elsewhere: "Aujourd'hui", "Hier", "Mardi", "12 sept."
    static func dayLabel(_ m: Moment, now: Moment) -> String {
        let days = now.dayNumber - m.dayNumber
        switch days {
        case 0: return today
        case 1: return yesterday
        case 2...6:
            let name = weekdays[m.weekday - 1]
            return name.prefix(1).uppercased() + name.dropFirst()
        default: return shortDay(m)
        }
    }

    /// Day separator in a conversation: "Aujourd'hui 09:14", "Hier 22:30", "sam. 12 sept. 21:40".
    static func separator(_ m: Moment, now: Moment) -> String {
        let days = now.dayNumber - m.dayNumber
        switch days {
        case 0: return "\(today) \(m.clockText)"
        case 1: return "\(yesterday) \(m.clockText)"
        default: return "\(shortWeekdayAndDay(m)) \(m.clockText)"
        }
    }

    /// "sam. 12 sept." / "Sat, Sep 12"
    private static func shortWeekdayAndDay(_ m: Moment) -> String {
        "\(weekdays[m.weekday - 1].prefix(3))\(english ? "," : ".") \(shortDay(m))"
    }

    private static func slashed(_ m: Moment) -> String {
        english ? "\(pad(m.month))/\(pad(m.day))/\(m.year)" : "\(pad(m.day))/\(pad(m.month))/\(m.year)"
    }

    /// "2:31" / "0:38"
    static func duration(_ seconds: Int) -> String { "\(seconds / 60):\(pad(seconds % 60))" }

    /// Countdown "07:59"
    static func countdown(_ seconds: Double) -> String {
        let s = Int(seconds.rounded(.up))
        return "\(pad(s / 60)):\(pad(s % 60))"
    }

    private static func pad(_ v: Int) -> String { v < 10 ? "0\(v)" : "\(v)" }
}
#endif
