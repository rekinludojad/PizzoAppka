import SwiftUI
import UniformTypeIdentifiers

struct BakeLog: Codable, Equatable {
    var ovenTemp = 450.0
    var seconds = 75
    var rating = 3
}

struct Backup: Codable {
    var recipes: [Recipe]
    var batches: [Batch]
    var starters: [Starter]?
    var flours: [FlourProfile]?
}

struct DiaryView: View {
    var recipes: Store
    var batches: BatchStore
    @State var file: URL?
    @State var csv: URL?
    @State var importing = false
    @State var message: String?

    var body: some View {
        List {
            Section("Wypieki") {
                let baked = batches.batches.filter { $0.bake != nil }
                if baked.isEmpty { Text("Wpis pojawi się po zapisaniu wypieku w partii na etapie Wypiek.") }
                ForEach(baked) { batch in
                    if let bake = batch.bake {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(batch.recipe.name).font(.headline)
                            Text(batch.events.last?.start.formatted() ?? "")
                            Text("\(bake.ovenTemp.formatted()) °C, \(bake.seconds) s, ocena \(bake.rating) z 5")
                            Text("Hydratacja \(batch.recipe.hydration.formatted())%, drożdże \(batch.recipe.yeast.formatted())%").foregroundStyle(.secondary)
                            if !batch.notes.isEmpty { Text(batch.notes).foregroundStyle(.secondary) }
                        }
                    }
                }
            }
            Section("Mąka z ostatnich 30 dni (wg partii)") {
                if usage.isEmpty { Text("Brak partii z tego okresu.") }
                ForEach(usage, id: \.name) { item in
                    LabeledContent(item.name, value: "\((item.grams / 1000).formatted(.number.precision(.fractionLength(1)))) kg")
                }
            }
            Section("Prognoza a rzeczywistość") {
                let measured = batches.batches.filter { $0.realPeak != nil }
                if measured.isEmpty { Text("Naciśnij kalibrację pod wykresem, gdy ciasto ma szczyt.") }
                ForEach(measured) { batch in
                    LabeledContent(batch.recipe.name, value: difference(batch))
                }
                if let csv { ShareLink("Eksportuj dane do arkusza (CSV)", item: csv) }
            }
            Section("Kopia zapasowa") {
                if let file { ShareLink("Eksportuj receptury i partie", item: file) }
                Button("Importuj kopię") { importing = true }
                if let message { Text(message).foregroundStyle(.secondary) }
            }
        }
        .navigationTitle("Dziennik")
        .task { export(); exportCSV() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in load(result) }
    }

    private var usage: [(name: String, grams: Double)] {
        var sum: [String: Double] = [:]
        let since = Date.now.addingTimeInterval(-30 * 86400)
        for batch in batches.batches where (batch.events.first?.start ?? .distantPast) > since {
            let names = Set(batch.recipe.flours.map(\.name))
            for item in batch.recipe.ingredients() where names.contains(item.name) {
                sum[item.name, default: 0] += item.grams
            }
        }
        return sum.map { (name: $0.key, grams: $0.value) }.sorted { $0.grams > $1.grams }
    }

    private func difference(_ batch: Batch) -> String {
        guard let real = batch.realPeak, let predicted = batch.predictedPeak else { return "brak prognozy" }
        let hours = real.timeIntervalSince(predicted) / 3600
        return "\(abs(hours).formatted(.number.precision(.fractionLength(1)))) h \(hours < 0 ? "wcześniej" : "później")"
    }

    private func csvField(_ value: String) -> String {
        "\"" + value.replacingOccurrences(of: "\"", with: "\"\"").replacingOccurrences(of: "\r\n", with: " ").replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ") + "\""
    }

    private func exportCSV() {
        var rows = ["receptura;kulki;waga g;hydratacja;sól;drożdże;rodzaj;zakwas;temp. ciasta;etapy;prognoza szczytu;faktyczny szczyt;piec;sekundy;ocena;notatki"]
        for b in batches.batches {
            let r = b.recipe
            let stages = b.events.map { "\($0.stage.rawValue) \($0.temp.formatted()) °C od \($0.start.formatted())" }.joined(separator: " | ")
            let fields: [String] = [r.name, "\(r.balls)", r.ballWeight.formatted(), r.hydration.formatted(), r.salt.formatted(),
                r.yeast.formatted(), r.yeastType, (r.starter ?? 0).formatted(), b.doughTemp.formatted(), stages,
                b.predictedPeak?.formatted() ?? "", b.realPeak?.formatted() ?? "",
                b.bake?.ovenTemp.formatted() ?? "", b.bake.map { "\($0.seconds)" } ?? "", b.bake.map { "\($0.rating)" } ?? "", b.notes]
            rows.append(fields.map { csvField($0) }.joined(separator: ";"))
        }
        let url = URL.temporaryDirectory.appending(path: "PizzApp-fermentacje.csv")
        // znacznik BOM, żeby arkusz poprawnie odczytał polskie znaki
        do {
            try ("\u{FEFF}" + rows.joined(separator: "\n")).write(to: url, atomically: true, encoding: .utf8)
            csv = url
        } catch { message = "Nie udało się przygotować pliku CSV." }
    }

    private func export() {
        let url = URL.temporaryDirectory.appending(path: "PizzApp-kopia.json")
        do {
            try JSONEncoder().encode(Backup(recipes: recipes.recipes, batches: batches.batches, starters: StarterStore.shared.starters, flours: FlourStore.shared.flours)).write(to: url, options: .atomic)
            file = url
        } catch { message = "Nie udało się przygotować kopii." }
    }

    /// Import tylko dodaje brakujące pozycje. Niczego nie nadpisuje ani nie usuwa.
    private func load(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let backup = try JSONDecoder().decode(Backup.self, from: Data(contentsOf: url))
            let r = recipes.merge(backup.recipes)
            let b = batches.merge(backup.batches)
            StarterStore.shared.merge(backup.starters ?? [])
            FlourStore.shared.merge(backup.flours ?? [])
            message = "Dodano receptury: \(r), partie: \(b)."
            export()
        } catch { message = "Nie udało się odczytać tego pliku. Dane w aplikacji bez zmian." }
    }
}

struct BakeSection: View {
    @Binding var batch: Batch

    var body: some View {
        Section("Wypiek") {
            if let bake = batch.bake {
                let value = Binding(get: { batch.bake ?? bake }, set: { batch.bake = $0 })
                Stepper("Piec: \(bake.ovenTemp.formatted()) °C", value: value.ovenTemp, in: 200...550, step: 5)
                Stepper("Czas: \(bake.seconds) s", value: value.seconds, in: 30...900, step: 5)
                Stepper("Ocena: \(bake.rating) z 5", value: value.rating, in: 1...5)
            } else {
                Button("Zapisz wypiek w dzienniku") { batch.bake = BakeLog() }
            }
        }
    }
}
