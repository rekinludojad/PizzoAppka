import SwiftUI
import Charts
import UserNotifications

struct Batch: Codable, Identifiable, Equatable {
    var id = UUID()
    var recipe: Recipe
    var doughTemp = 23.0
    var calibration = 1.0
    var notes = ""
    var made: Int?
    var bake: BakeLog?
    var predictedPeak: Date?
    var realPeak: Date?
    var events: [Event]
}

@Observable final class BatchStore {
    var batches: [Batch] = []
    var error: String?
    private var canWrite = true
    private let url = URL.documentsDirectory.appending(path: "batches.json")

    init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do { batches = try JSONDecoder().decode([Batch].self, from: Data(contentsOf: url)) }
        catch { canWrite = false; self.error = "Nie udało się odczytać partii. Plik pozostaje nienaruszony." }
    }

    func start(_ recipe: Recipe, at stage: Stage) {
        let d = stage.defaults
        let learned = batches.first { $0.recipe.name == recipe.name }?.calibration ?? 1
        let batch = Batch(recipe: recipe, calibration: learned, events: [Event(stage: stage, start: .now, temp: d.temp, minutes: d.minutes)])
        batches.insert(batch, at: 0)
        write()
        notify(batch)
        LiveActivity.sync(batch)
        Task { await Alarms.sync(batch) }
    }

    func update(_ batch: Batch) {
        guard let i = batches.firstIndex(where: { $0.id == batch.id }) else { return }
        batches[i] = batch
        write()
        notify(batch)
        LiveActivity.sync(batch)
        Task { await Alarms.sync(batch) }
    }

    func merge(_ incoming: [Batch]) -> Int {
        guard canWrite else { return 0 }
        let new = incoming.filter { item in !batches.contains { $0.id == item.id } }
        batches.append(contentsOf: new)
        batches.sort { ($0.events.first?.start ?? .distantPast) > ($1.events.first?.start ?? .distantPast) }
        write()
        return new.count
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { batches[$0].id.uuidString }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        for i in offsets {
            let id = batches[i].id
            LiveActivity.stop(id)
            Task { await Alarms.stop(id) }
        }
        batches.remove(atOffsets: offsets)
        write()
    }

    private func write() {
        guard canWrite else { return }
        do { try JSONEncoder().encode(batches).write(to: url, options: .atomic); error = nil }
        catch { self.error = "Zapis nieudany: \(error.localizedDescription)" }
    }

    private func notify(_ batch: Batch) {
        let center = UNUserNotificationCenter.current()
        let id = batch.id.uuidString
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard let event = batch.events.last, event.minutes > 0 else { return }
        let wait = event.start.addingTimeInterval(Double(event.minutes) * 60).timeIntervalSinceNow
        guard wait > 0 else { return }
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = batch.recipe.name
            content.body = "Koniec etapu: \(event.stage.rawValue)"
            content.sound = .default
            center.add(UNNotificationRequest(identifier: id, content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: wait, repeats: false)))
        }
    }
}

struct BatchList: View {
    var store: BatchStore
    @State var toDelete: IndexSet?
    var body: some View {
        NavigationStack {
            List {
                if let error = store.error { Text(error).foregroundStyle(.red) }
                if store.batches.isEmpty { Text("Rozpocznij partię w zakładce Receptura.") }
                ForEach(store.batches) { batch in
                    NavigationLink {
                        BatchView(store: store, batch: batch)
                    } label: {
                        VStack(alignment: .leading) {
                            Text("\(batch.recipe.name), \(batch.recipe.balls) x \(batch.recipe.ballWeight.formatted()) g")
                            Text("\(batch.events.last?.stage.rawValue ?? ""), \(batch.events.first?.start.formatted() ?? "")").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button("Zrób znowu") { store.start(batch.recipe, at: .knead) }.tint(.orange)
                    }
                }
                .onDelete { toDelete = $0 }
            }
            .navigationTitle("Partie")
            .alert("Usunąć partię z historii?", isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } })) {
                Button("Usuń", role: .destructive) {
                    if let toDelete { store.delete(at: toDelete) }
                    toDelete = nil
                }
                Button("Anuluj", role: .cancel) { toDelete = nil }
            } message: { Text("Tego nie można cofnąć. Wpis w dzienniku też zniknie.") }
        }
    }
}

struct BatchView: View {
    var store: BatchStore
    @State var batch: Batch

    var body: some View {
        Form {
            TimelineView(.periodic(from: .now, by: 60)) { context in forecast(now: context.date) }
            if let current = batch.events.last {
                Section(current.stage.rawValue) {
                    if [.autolyse, .knead, .rest, .balling].contains(current.stage) { DoughAnimation(stage: current.stage) }
                    LabeledContent("Trwa") { Text(current.start, style: .timer).monospacedDigit() }
                    if current.stage == .balling {
                        BallCounter(batch: $batch)
                        ProgressView(value: Double(batch.made ?? 0), total: Double(batch.recipe.balls))
                    }
                    ForEach(Stage.allCases.drop { $0 != current.stage }.dropFirst(), id: \.self) { stage in
                        Button("Rozpocznij: \(stage.rawValue)") {
                            batch.events.append(Event(stage: stage, start: .now, temp: stage.defaults.temp, minutes: stage.defaults.minutes))
                        }
                    }
                }
            }
            if batch.events.last?.stage == .bake { BakeSection(batch: $batch) }
            Section("Przebieg i korekty") {
                ForEach($batch.events) { $event in
                    VStack(alignment: .leading) {
                        Text(event.stage.rawValue).font(.headline)
                        DatePicker("Początek", selection: $event.start, in: range(event))
                        Stepper("Temperatura: \(event.temp.formatted()) °C", value: $event.temp, in: 0...35, step: 0.5)
                        Stepper("Plan: \(event.minutes) min", value: $event.minutes, in: 0...10080, step: 15)
                    }
                }
                if batch.events.count > 1 { Button("Cofnij ostatni etap", role: .destructive) { batch.events.removeLast() } }
            }
            Section("Ciasto i notatki") {
                Stepper("Temperatura po wyrabianiu: \(batch.doughTemp.formatted()) °C", value: $batch.doughTemp, in: 10...35, step: 0.5)
                TextField("Notatki", text: $batch.notes, axis: .vertical)
            }
        }
        .navigationTitle(batch.recipe.name)
        .onChange(of: batch.events.last?.stage, initial: true) { _, stage in
            UIApplication.shared.isIdleTimerDisabled = stage == .knead || stage == .balling
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onAppear { if let fresh = store.batches.first(where: { $0.id == batch.id }) { batch = fresh } }
        .onChange(of: batch) { store.update(batch) }
    }

    private func range(_ event: Event) -> ClosedRange<Date> {
        let i = batch.events.firstIndex { $0.id == event.id } ?? 0
        let low = i > 0 ? batch.events[i - 1].start : Date.distantPast
        let high = i + 1 < batch.events.count ? batch.events[i + 1].start : Date.now
        return low...max(low, high)
    }

    @ViewBuilder private func forecast(now: Date) -> some View {
        let model = Fermentation(recipe: batch.recipe, calibration: batch.calibration)
        let end = now.addingTimeInterval(72 * 3600)
        let points = model.curve(batch.events, doughTemp: batch.doughTemp, until: end)
        let spread = batch.calibration == 1 ? 1.3 : 1.15
        let early = peakDate(batch.calibration * spread, end)
        let late = peakDate(batch.calibration / spread, end)
        let current = points.last { $0.date <= now }?.progress ?? 0
        let temp = points.last { $0.date <= now }?.temp ?? batch.doughTemp
        Section("Fermentacja (szacunek)") {
            if batch.recipe.yeast <= 0 && (batch.recipe.starter ?? 0) <= 0 {
                Text("Podaj drożdże lub zakwas w recepturze, aby zobaczyć prognozę.")
            } else {
                Gauge(value: min(current, 1.5), in: 0...1.5) { Text(phase(current)) } currentValueLabel: { Text("\(Int(current * 100))%") }
                LabeledContent("Szacowana temp. ciasta", value: "\(temp.formatted(.number.precision(.fractionLength(1)))) °C")
                LabeledContent("Szczyt od", value: label(early))
                LabeledContent("Szczyt do", value: label(late))
                if let from = points.first(where: { $0.progress >= 0.85 })?.date {
                    LabeledContent("Okno wypieku od", value: label(from))
                }
                if current > batch.recipe.overproofLimit { Text("Ryzyko przefermentowania").foregroundStyle(.red) }
                Chart {
                    ForEach(points.filter { $0.progress <= 1.5 }, id: \.date) { p in
                        LineMark(x: .value("Czas", p.date), y: .value("Postęp", p.progress * 100))
                    }
                    ForEach(batch.events) { e in
                        RuleMark(x: .value("Etap", e.start)).foregroundStyle(.gray.opacity(0.4))
                    }
                    RuleMark(x: .value("Teraz", now))
                    RuleMark(y: .value("Szczyt", 100)).lineStyle(StrokeStyle(dash: [4]))
                }
                .frame(height: 200)
                Text("Temperatura ciasta (°C)").font(.caption)
                Chart(points.filter { $0.progress <= 1.5 }, id: \.date) { p in
                    LineMark(x: .value("Czas", p.date), y: .value("°C", p.temp))
                }
                .frame(height: 90)
                Text("Prognoza zakłada temperaturę bieżącego etapu. Zakres zawęża się po kalibracji.").font(.caption).foregroundStyle(.secondary)
                Button("Ciasto ma szczyt teraz (kalibruj)") {
                    if current > 0.2 {
                        if batch.realPeak == nil {
                            batch.predictedPeak = peakDate(batch.calibration, end)
                            batch.realPeak = now
                        }
                        batch.calibration = min(4, max(0.25, batch.calibration / current))
                    }
                }
            }
        }
    }

    private func peakDate(_ calibration: Double, _ end: Date) -> Date? {
        Fermentation(recipe: batch.recipe, calibration: calibration)
            .curve(batch.events, doughTemp: batch.doughTemp, until: end).first { $0.progress >= 1 }?.date
    }

    private func label(_ date: Date?) -> String {
        date?.formatted(date: .abbreviated, time: .shortened) ?? "poza 72 h"
    }

    private func phase(_ p: Double) -> String {
        p < 0.15 ? "Rozruch" : p < 0.85 ? "Aktywny wzrost" : p <= batch.recipe.overproofLimit ? "Okno wypieku" : "Po szczycie"
    }
}

/// Przy dużych partiach liczy się kuwetami. Przyciski są duże, żeby trafić w nie w mące.
struct BallCounter: View {
    @Binding var batch: Batch
    @AppStorage("perCrate") var perCrate = 6

    var body: some View {
        let total = batch.recipe.balls
        let made = batch.made ?? 0
        Text("Gotowe kulki: \(made) z \(total)").font(.title.bold()).monospacedDigit()
        HStack {
            button("-1", -1)
            button("+1", 1)
            button("+ kuweta", perCrate)
        }
        Stepper("W kuwecie: \(perCrate)", value: $perCrate, in: 1...40)
        Text("Potrzebne kuwety: \((total + perCrate - 1) / perCrate)")
    }

    private func button(_ title: String, _ step: Int) -> some View {
        Button {
            batch.made = min(batch.recipe.balls, max(0, (batch.made ?? 0) + step))
        } label: {
            Text(title).font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
    }
}
