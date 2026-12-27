import SwiftUI

struct ProductionTools: View {
    var recipe: Recipe
    @AppStorage("mixerKg") var mixer = 30.0
    @AppStorage("targetTemp") var target = 23.0
    @AppStorage("flourTemp") var flour = 21.0
    @AppStorage("roomTemp") var room = 22.0
    @AppStorage("friction") var friction = 8.0

    var body: some View {
        let water = 3 * target - flour - room - friction
        let loads = max(1, Int((recipe.total / (mixer * 1000)).rounded(.up)))
        Section("Temperatura wody") {
            stepper("Cel dla ciasta", $target, 18...28)
            stepper("Mąka", $flour, 5...35)
            stepper("Sala", $room, 5...40)
            stepper("Tarcie miksera", $friction, 0...25)
            LabeledContent("Woda", value: "\(water.formatted()) °C")
            if water < 2 { Text("Potrzebna woda z lodem lub chłodniejsza mąka.").foregroundStyle(.orange) }
        }
        Section("Wsady do miksera") {
            Stepper("Pojemność: \(mixer.formatted()) kg ciasta", value: $mixer, in: 1...300, step: 1)
            LabeledContent("Liczba wsadów", value: "\(loads)")
            NavigationLink("Tryb ważenia") { WeighingView(recipe: recipe, loads: loads) }
                .disabled(!recipe.isValid)
        }
    }

    private func stepper(_ title: String, _ value: Binding<Double>, _ range: ClosedRange<Double>) -> some View {
        Stepper("\(title): \(value.wrappedValue.formatted()) °C", value: value, in: range, step: 0.5)
    }
}

/// Lista ważenia na jeden wsad. Ekran nie gaśnie, dopóki jest otwarta.
struct WeighingView: View {
    var recipe: Recipe
    var loads: Int
    @State var load = 1
    @State var done: Set<Int> = []

    var body: some View {
        List {
            Stepper("Wsad \(load) z \(loads)", value: $load, in: 1...loads)
            ForEach(Array(recipe.ingredients().enumerated()), id: \.offset) { index, item in
                Button {
                    if done.remove(index) == nil { done.insert(index) }
                } label: {
                    HStack {
                        Image(systemName: done.contains(index) ? "checkmark.circle.fill" : "circle").font(.title)
                        VStack(alignment: .leading) {
                            Text(item.name)
                            Text("\((item.grams / Double(loads)).formatted(.number.precision(.fractionLength(1)))) g")
                                .font(.system(size: 34, weight: .semibold, design: .rounded)).monospacedDigit()
                        }
                    }
                    .opacity(done.contains(index) ? 0.4 : 1)
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("Ważenie")
        .onChange(of: load) { done = [] }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
