import SwiftUI
import os

private let log = Logger(subsystem: "com.example.pocket.swift", category: "startup")

struct ContentView: View {
    let store: Store
    @Environment(\.scenePhase) private var scenePhase
    @State private var adding = false
    @State private var grown = false
    @State private var ready = false

    var body: some View {
        ZStack {
            Color.pocketBackground.ignoresSafeArea()

            ScrollViewReader { scroll in
                ZStack {
                    list
                    addButton
                    if adding {
                        AddSheet(close: { adding = false }) { cents, cat in
                            scroll.scrollTo("top", anchor: .top)
                            withAnimation(.pocket) {
                                store.add(cents: cents, cat: cat)
                                adding = false
                            }
                        }
                        .zIndex(1)
                    }
                }
            }
        }
        .onAppear {
            // Next runloop turn: the first frame with the list is on screen.
            DispatchQueue.main.async {
                if !ready {
                    ready = true
                    log.notice("POCKET_READY")
                }
                withAnimation(.pocket) { grown = true }
            }
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active { store.newDay() }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                header.id("top")
                ForEach(store.items) { item in
                    switch item {
                    case .header(_, let title):
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.muted)
                            .padding(.top, 24)
                            .padding(.bottom, 8)
                            .padding(.horizontal, 20)
                    case .row(let entry):
                        EntryRow(entry: entry) {
                            withAnimation(.pocket) { store.delete(entry.id) }
                        }
                        .transition(.opacity)
                    }
                }
            }
            .padding(.bottom, 96)
        }
        // Keeps scrolled rows from running under the clock and battery.
        .overlay(alignment: .top) {
            Color.clear
                .frame(height: 0)
                .background(Color.pocketBackground.ignoresSafeArea(edges: .top))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Pocket")
                .font(.system(size: 28, weight: .bold))
                .accessibilityIdentifier("title")
                .onLongPressGesture { withAnimation(.pocket) { store.reseed() } }
                .padding(.top, 16)
            Text("Last 7 days")
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
                .padding(.top, 12)
            CountingMoney(cents: grown ? Double(store.total) : 0)
                .font(.system(size: 40, weight: .bold))
            WeekChart(bars: store.bars, today: store.today, grown: grown)
                .padding(.top, 16)
        }
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 20)
        .animation(.pocket, value: store.total)
    }

    private var addButton: some View {
        Button {
            adding = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Color.accent, in: Circle())
        }
        .buttonStyle(PressScale())
        .accessibilityLabel("Add expense")
        .accessibilityIdentifier("add")
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
    }
}

/// Interpolates the number itself, so the total counts to its new value.
struct CountingMoney: View, @preconcurrency Animatable {
    var cents: Double
    var animatableData: Double {
        get { cents }
        set { cents = newValue }
    }
    var body: some View {
        Text(money(max(0, Int(cents.rounded()))))
            .monospacedDigit()
            .accessibilityIdentifier("total")
    }
}

struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.pocket, value: configuration.isPressed)
    }
}
