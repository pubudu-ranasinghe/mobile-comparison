// Checks the shared spec's seed values. Run: swiftc Pocket/Core.swift Checks/main.swift -o check && ./check
import Foundation

var failures = 0
func expect<T: Equatable>(_ actual: T, _ wanted: T, _ name: String) {
    if actual != wanted { failures += 1; print("FAIL \(name): \(actual), wanted \(wanted)") }
}

let today = Day.date("2027-01-01")
let thousand = seedEntries(count: 1000, today: today)
let bars = weekTotals(thousand, today: today)
expect(bars, [23385, 36022, 31904, 26429, 29774, 24459, 34359], "bars")
expect(money(bars.reduce(0, +)), "$2,063.32", "7-day total")
expect(money(bars[6]), "$343.59", "today")
expect(thousand.reduce(0) { $0 + $1.cents }, 2_512_248, "sum 1,000")
expect(seedEntries(count: 10_000, today: today).reduce(0) { $0 + $1.cents }, 25_456_973, "sum 10,000")
expect(thousand[0].cents, 1590, "first cents")
expect(thousand[0].cat, 5, "first category")
expect(thousand.sorted(by: newestFirst) == thousand, true, "seed is newest first")
expect(Day.header("2027-01-01", today: today), "Today", "today header")
expect(Day.header("2026-12-31", today: today), "Yesterday", "yesterday header")
expect(Day.header("2026-12-28", today: today), "Mon 28 Dec", "older header")
expect(money(5), "$0.05", "small")
expect(money(9_999_999), "$99,999.99", "large")
expect(["1", "2", "5"].reduce(0) { typed($1, onto: $0) }, 125, "digits")
expect(typed("00", onto: 125), 12500, "double zero")
expect(typed("⌫", onto: 125), 12, "backspace")
expect(typed("9", onto: 9_999_999), 9_999_999, "maximum")

print(failures == 0 ? "All checks passed" : "\(failures) checks failed")
exit(failures == 0 ? 0 : 1)
