import SwiftUI

/// Scrim plus bottom sheet. Slides itself in and out so the shared spring drives both.
struct AddSheet: View {
    let close: () -> Void
    let save: (_ cents: Int, _ cat: Int) -> Void

    @State private var shown = false
    @State private var cents = 0
    @State private var cat = 0

    private let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "00", "0", "⌫"]

    var body: some View {
        GeometryReader { screen in
            ZStack(alignment: .bottom) {
                Color.black.opacity(shown ? 0.4 : 0)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss(then: close) }
                    .accessibilityIdentifier("scrim")
                sheet
                    .offset(y: shown ? 0 : screen.size.height)
            }
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { dismiss(then: close) }
        .onAppear { withAnimation(.pocket) { shown = true } }
    }

    private func dismiss(then action: @escaping () -> Void) {
        withAnimation(.pocket) { shown = false } completion: { action() }
    }

    private var sheet: some View {
        VStack(spacing: 16) {
            Text(money(cents))
                .font(.system(size: 48, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Color.ink)
                .accessibilityIdentifier("amount")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                      spacing: 8) {
                ForEach(categories.indices, id: \.self) { i in
                    Button { cat = i } label: {
                        Text(categories[i].name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(cat == i ? .white : Color.ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(cat == i ? Color(rgb: categories[i].rgb) : Color.chip,
                                        in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(cat == i ? .isSelected : [])
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3),
                      spacing: 0) {
                ForEach(keys, id: \.self) { key in
                    Button(key) { cents = typed(key, onto: cents) }
                        .buttonStyle(KeyStyle())
                        .accessibilityIdentifier("key-\(key)")
                }
            }

            Button {
                dismiss { save(cents, cat) }
            } label: {
                Text("Save")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.accent, in: RoundedRectangle(cornerRadius: 16))
                    .opacity(cents == 0 ? 0.4 : 1)
            }
            .buttonStyle(.plain)
            .disabled(cents == 0)
            .accessibilityIdentifier("save")
        }
        .padding(20)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                .fill(Color.surface)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

private struct KeyStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 24, weight: .medium))
            .foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(configuration.isPressed ? Color.chip : .clear,
                        in: RoundedRectangle(cornerRadius: 16))
            .contentShape(Rectangle())
    }
}
