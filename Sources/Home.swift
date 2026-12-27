import SwiftUI

struct HomeView: View {
    var store: BatchStore
    var recipes: Store
    @Binding var tab: Int

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(store.batches.filter { $0.events.last?.stage != .bake && $0.bake == nil }) { batch in
                    if let event = batch.events.last {
                        NavigationLink(value: batch.id) {
                            VStack(alignment: .leading, spacing: 8) {
                                DoughAnimation(stage: event.stage)
                                Text(event.stage.rawValue).font(.title2.bold())
                                Text("\(batch.recipe.name), \(batch.recipe.balls) kulek").foregroundStyle(.secondary)
                                Text(event.start, style: .timer).font(.system(size: 34, weight: .semibold, design: .rounded)).monospacedDigit()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(20)
                            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
                        }
                        .buttonStyle(.plain)
                    }
                    }
                    tile("Nowe ciasto", "Receptura, składniki i dobór drożdży", "plus.circle.fill", 1)
                    tile("Partie", "Etapy, fermentacja i historia: \(store.batches.count)", "clock.arrow.circlepath", 2)
                    tile("Nauka", "Tutoriale, mąki i rozwiązywanie problemów", "book.fill", 3)
                    NavigationLink("Moje mąki") { FloursView() }
                        .buttonStyle(.glass)
                        .controlSize(.large)
                    NavigationLink("Zakwasy i lievito madre") { StartersView() }
                        .buttonStyle(.glass)
                        .controlSize(.large)
                    NavigationLink("Dziennik wypieków i kopia zapasowa") {
                        DiaryView(recipes: recipes, batches: store)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.large)
                }
                .padding()
            }
            .background(LinearGradient(colors: [Color(red: 0.24, green: 0.09, blue: 0.05), .black], startPoint: .top, endPoint: .center))
            .navigationTitle("PizzApp")
            .navigationDestination(for: UUID.self) { id in
                if let batch = store.batches.first(where: { $0.id == id }) { BatchView(store: store, batch: batch) }
            }
        }
    }

    private func tile(_ title: String, _ subtitle: String, _ icon: String, _ target: Int) -> some View {
        Button { tab = target } label: {
            HStack(spacing: 16) {
                Image(systemName: icon).font(.title).foregroundStyle(.orange).frame(width: 40)
                VStack(alignment: .leading) {
                    Text(title).font(.title3.bold())
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(20)
            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 24))
        }
        .buttonStyle(.plain)
    }
}

struct YeastPlanner: View {
    @Binding var recipe: Recipe
    @State var room = 2.0
    @State var fridge = 22.0
    @State var temper = 3.0
    @State var roomTemp = 23.0
    @State var fridgeTemp = 4.0
    @State var bakeAt = Date.now.addingTimeInterval(86400)

    var body: some View {
        let yeast = Fermentation.suggestYeast(recipe, calibration: 1, room: room, fridge: fridge, temper: temper, fridgeTemp: fridgeTemp, roomTemp: roomTemp)
        Section("Dobór drożdży do planu") {
            Stepper("Przed lodówką: \(room.formatted()) h", value: $room, in: 0...24, step: 0.5)
            Stepper("Lodówka: \(fridge.formatted()) h", value: $fridge, in: 0...96, step: 1)
            Stepper("Temperowanie: \(temper.formatted()) h", value: $temper, in: 0...12, step: 0.5)
            Stepper("Otoczenie: \(roomTemp.formatted()) °C", value: $roomTemp, in: 15...32, step: 0.5)
            Stepper("Lodówka: \(fridgeTemp.formatted()) °C", value: $fridgeTemp, in: 0...10, step: 0.5)
            if let yeast {
                Button("Ustaw \(yeast.formatted())% (\(recipe.yeastType.lowercased()))") { recipe.yeast = yeast }
            } else {
                Text("Tego planu nie da się dopasować samymi drożdżami.").foregroundStyle(.secondary)
            }
            DatePicker("Wypiek o", selection: $bakeAt)
            time("Koniec wyrabiania", room + fridge + temper)
            time("Wstaw do lodówki", fridge + temper)
            time("Wyjmij z lodówki", temper)
        }
    }
    private func time(_ label: String, _ hoursBefore: Double) -> some View {
        LabeledContent(label, value: bakeAt.addingTimeInterval(-hoursBefore * 3600).formatted(date: .abbreviated, time: .shortened))
    }
}
