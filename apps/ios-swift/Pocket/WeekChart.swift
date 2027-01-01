import SwiftUI

/// Seven bars drawn as shapes, with weekday initials under them.
struct WeekChart: View {
    let bars: [Int]
    let today: Date
    let grown: Bool

    var body: some View {
        let largest = max(bars.max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7, id: \.self) { i in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(i == 6 ? Color.accent : Color.barIdle)
                        .frame(height: grown ? max(4, CGFloat(bars[i]) / CGFloat(largest) * 96) : 0)
                        .frame(height: 96, alignment: .bottom)
                    Text(initial(i))
                        .font(.system(size: 11))
                        .foregroundStyle(Color.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .animation(.pocket, value: bars)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Daily totals: " + bars.map(money).joined(separator: ", "))
    }

    private func initial(_ i: Int) -> String {
        String(Day.weekdays[Day.weekdayIndex(Day.adding(i - 6, to: today))].prefix(1))
    }
}
