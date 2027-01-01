import SwiftUI

struct EntryRow: View {
    let entry: Entry
    let delete: () -> Void

    @State private var offset: CGFloat = 0
    @State private var width: CGFloat = 0
    /// nil until a drag picks a direction; false means the scroll view owns it.
    @State private var horizontal: Bool?
    @GestureState private var dragging = false

    var body: some View {
        content
            .background(Color.pocketBackground)
            .offset(x: offset)
            .background(alignment: .trailing) {
                if offset < 0 {
                    Color.danger.overlay(alignment: .trailing) {
                        Text("Delete")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.trailing, 20)
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .contentShape(Rectangle())
            .simultaneousGesture(swipe)
            .onChange(of: dragging) {
                // The system cancelled the drag (onEnded never ran): spring back.
                if !dragging, horizontal != nil { release(predicted: 0) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("row-\(entry.id)")
            .accessibilityAction(named: "Delete", delete)
    }

    private var content: some View {
        let category = categories[entry.cat]
        return HStack(spacing: 12) {
            Circle()
                .fill(Color(rgb: category.rgb))
                .frame(width: 40, height: 40)
                .overlay {
                    Text(category.name.prefix(1))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.ink)
                Text("\(category.name) · \(clockTime(entry.minute))")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            Text(money(entry.cents))
                .font(.system(size: 16, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color.ink)
        }
        .padding(.horizontal, 20)
        .frame(height: 64)
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 16)
            .updating($dragging) { _, state, _ in state = true }
            .onChanged { drag in
                if horizontal == nil {
                    horizontal = abs(drag.translation.width) > abs(drag.translation.height)
                }
                if horizontal == true { offset = min(0, drag.translation.width) }
            }
            .onEnded { drag in release(predicted: drag.translation.width) }
    }

    private func release(predicted: CGFloat) {
        let remove = horizontal == true && width > 0 && -predicted > width * 0.4
        horizontal = nil
        if remove {
            withAnimation(.pocket) { offset = -width } completion: { delete() }
        } else {
            withAnimation(.pocket) { offset = 0 }
        }
    }
}
