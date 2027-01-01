// Foundation-only logic: data, seed, dates and formatting. Also compiled by Checks/.
import Foundation

struct Entry: Codable, Equatable, Identifiable {
    var id: Int
    var cents: Int
    var cat: Int
    var note: String
    var date: String  // local yyyy-MM-dd
    var minute: Int   // minutes after midnight
}

struct PocketFile: Codable {
    var version = 1
    var entries: [Entry]
}

struct Category {
    let name: String
    let rgb: UInt32
    let notes: [String]
}

let categories = [
    Category(name: "Food", rgb: 0xE8833A, notes: ["Lunch", "Groceries", "Coffee"]),
    Category(name: "Transport", rgb: 0x3B82C4, notes: ["Train ticket", "Fuel", "Taxi"]),
    Category(name: "Shopping", rgb: 0xB45BC9, notes: ["Clothes", "Books", "Gift"]),
    Category(name: "Home", rgb: 0x2F9E6E, notes: ["Supplies", "Electricity", "Internet"]),
    Category(name: "Fun", rgb: 0xD9507A, notes: ["Cinema", "Concert", "Games"]),
    Category(name: "Health", rgb: 0x1F9EA8, notes: ["Pharmacy", "Gym", "Dentist"]),
]

/// Calendar arithmetic on yyyy-MM-dd strings. Noon avoids daylight-saving edges.
enum Day {
    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }()
    static let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    static let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                         "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    static func string(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    static func date(_ string: String) -> Date {
        let p = string.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return Date(timeIntervalSince1970: 0) }
        return calendar.date(from: DateComponents(year: p[0], month: p[1], day: p[2], hour: 12))!
    }

    static func adding(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date)!
    }

    static func weekdayIndex(_ date: Date) -> Int { calendar.component(.weekday, from: date) - 1 }

    static func header(_ day: String, today: Date) -> String {
        if day == string(today) { return "Today" }
        if day == string(adding(-1, to: today)) { return "Yesterday" }
        let d = date(day)
        let c = calendar.dateComponents([.month, .day], from: d)
        return "\(weekdays[weekdayIndex(d)]) \(c.day!) \(months[c.month! - 1])"
    }
}

/// `$1,234.56` in every locale.
func money(_ cents: Int) -> String {
    var whole = String(cents / 100)
    var i = whole.count - 3
    while i > 0 {
        whole.insert(",", at: whole.index(whole.startIndex, offsetBy: i))
        i -= 3
    }
    return "$\(whole).\(String(format: "%02d", cents % 100))"
}

func clockTime(_ minute: Int) -> String {
    String(format: "%02d:%02d", minute / 60, minute % 60)
}

struct XorShift {
    var x: UInt32 = 2027
    mutating func next() -> UInt32 {
        x ^= x << 13
        x ^= x >> 17
        x ^= x << 5
        return x
    }
}

func seedEntries(count: Int, today: Date) -> [Entry] {
    var random = XorShift()
    var day = ""
    return (0..<count).map { i in
        let cat = Int(random.next() % 6)
        let cents = 100 + Int(random.next() % 4900)
        let note = categories[cat].notes[Int(random.next() % 3)]
        if i % 12 == 0 { day = Day.string(Day.adding(-(i / 12), to: today)) }
        return Entry(id: i + 1, cents: cents, cat: cat, note: note, date: day,
                     minute: 1320 - (i % 12) * 75)
    }
}

func newestFirst(_ a: Entry, _ b: Entry) -> Bool {
    if a.date != b.date { return a.date > b.date }
    if a.minute != b.minute { return a.minute > b.minute }
    return a.id > b.id
}

/// Day totals from six days ago to today.
func weekTotals(_ entries: [Entry], today: Date) -> [Int] {
    let days = (0..<7).map { Day.string(Day.adding($0 - 6, to: today)) }
    var totals = [Int](repeating: 0, count: 7)
    for e in entries {
        if let i = days.firstIndex(of: e.date) { totals[i] += e.cents }
    }
    return totals
}

enum ListItem: Identifiable {
    case header(day: String, title: String)
    case row(Entry)

    var id: String {
        switch self {
        case .header(let day, _): return day
        case .row(let e): return String(e.id)
        }
    }
}

/// Flattens sorted entries into headers and rows so the lazy list only builds what is visible.
func listItems(_ sorted: [Entry], today: Date) -> [ListItem] {
    var items: [ListItem] = []
    items.reserveCapacity(sorted.count + sorted.count / 8)
    var day = ""
    for e in sorted {
        if e.date != day {
            day = e.date
            items.append(.header(day: day, title: Day.header(day, today: today)))
        }
        items.append(.row(e))
    }
    return items
}

/// Keypad input in cents. Keys past $99,999.99 are ignored.
func typed(_ key: String, onto cents: Int) -> Int {
    if key == "⌫" { return cents / 10 }
    var value = cents
    for c in key {
        let next = value * 10 + c.wholeNumberValue!
        if next > 9_999_999 { return cents }
        value = next
    }
    return value
}
