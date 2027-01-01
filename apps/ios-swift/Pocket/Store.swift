import SwiftUI

@MainActor @Observable
final class Store {
    private(set) var entries: [Entry] = []  // newest first
    private(set) var items: [ListItem] = []
    private(set) var bars = [Int](repeating: 0, count: 7)
    private(set) var today = Date()

    var total: Int { bars.reduce(0, +) }

    @ObservationIgnored private let writer = DispatchQueue(label: "pocket.save", qos: .utility)
    @ObservationIgnored private let url = URL.applicationSupportDirectory.appending(path: "pocket.json")

    init() {
        if let data = try? Data(contentsOf: url),
           let file = try? JSONDecoder().decode(PocketFile.self, from: data) {
            entries = file.entries.sorted(by: newestFirst)
        } else {
            entries = seedEntries(count: 1000, today: today)
            save()
        }
        refresh()
    }

    func add(cents: Int, cat: Int) {
        today = Date()
        let c = Day.calendar.dateComponents([.hour, .minute], from: today)
        let entry = Entry(id: (entries.map(\.id).max() ?? 0) + 1, cents: cents, cat: cat,
                          note: "New expense", date: Day.string(today),
                          minute: c.hour! * 60 + c.minute!)
        let index = entries.firstIndex { newestFirst(entry, $0) } ?? entries.endIndex
        entries.insert(entry, at: index)
        refresh()
        save()
    }

    func delete(_ id: Int) {
        entries.removeAll { $0.id == id }
        refresh()
        save()
    }

    /// Long press on the title: swap between 1,000 and the 10,000 row stress test.
    func reseed() {
        today = Date()
        entries = seedEntries(count: entries.count > 5000 ? 1000 : 10_000, today: today)
        refresh()
        save()
    }

    /// Called when the app returns to the foreground, so "Today" stays right.
    func newDay() {
        guard Day.string(Date()) != Day.string(today) else { return }
        today = Date()
        refresh()
    }

    private func refresh() {
        items = listItems(entries, today: today)
        bars = weekTotals(entries, today: today)
    }

    private func save() {
        let file = PocketFile(entries: entries)
        let url = url
        writer.async {
            do {
                try FileManager.default.createDirectory(
                    at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                // .atomic writes a temporary file and renames it over the old one.
                try JSONEncoder().encode(file).write(to: url, options: .atomic)
            } catch {
                print("pocket: save failed: \(error)")
            }
        }
    }
}
