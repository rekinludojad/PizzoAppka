import SwiftUI

struct Feeding: Codable, Identifiable, Equatable {
    var id = UUID()
    var date = Date.now
    var hoursToPeak: Double?
}

struct Starter: Codable, Identifiable, Equatable {
    var id = UUID()
    var name = "Lievito madre"
    var hydration = 45.0
    var usualHours = 4.0
    var feedings: [Feeding] = []

    /// Aktywność względem Twojego typowego czasu do szczytu.
    var activity: Double {
        guard let last = feedings.last(where: { $0.hoursToPeak != nil })?.hoursToPeak, last > 0 else { return 100 }
        return min(150, max(50, (usualHours / last * 100).rounded()))
    }
}

@Observable final class StarterStore {
    static let shared = StarterStore()
    var starters: [Starter] = [] { didSet { write() } }
    var error: String?
    private var canWrite = true
    private let url = URL.documentsDirectory.appending(path: "starters.json")

    private init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do { starters = try JSONDecoder().decode([Starter].self, from: Data(contentsOf: url)) }
        catch { canWrite = false; self.error = "Nie udało się odczytać zakwasów. Plik pozostaje nienaruszony." }
    }

    func merge(_ incoming: [Starter]) {
        starters += incoming.filter { item in !starters.contains { $0.id == item.id } }
    }

    private func write() {
        guard canWrite else { return }
        do { try JSONEncoder().encode(starters).write(to: url, options: .atomic) }
        catch { self.error = "Zapis zakwasów nieudany." }
    }
}

struct StartersView: View {
    @Bindable var store = StarterStore.shared

    var body: some View {
        List {
            if let error = store.error { Text(error).foregroundStyle(.red) }
            ForEach($store.starters) { $starter in
                NavigationLink("\(starter.name), aktywność \(starter.activity.formatted())%") { StarterView(starter: $starter) }
            }
            .onDelete { store.starters.remove(atOffsets: $0) }
            Button("Dodaj zakwas") { store.starters.append(Starter()) }
        }
        .navigationTitle("Zakwasy")
    }
}

struct StarterView: View {
    @Binding var starter: Starter
    @State var amount = 200.0
    @State var ratio = 1.0

    var body: some View {
        let flour = amount * ratio
        Form {
            TextField("Nazwa", text: $starter.name)
            Stepper("Hydratacja: \(starter.hydration.formatted())%", value: $starter.hydration, in: 40...130, step: 5)
            Stepper("Typowy szczyt: \(starter.usualHours.formatted()) h", value: $starter.usualHours, in: 1...24, step: 0.5)
            Section("Dokarmianie") {
                Stepper("Zakwas: \(amount.formatted()) g", value: $amount, in: 10...5000, step: 10)
                Stepper("Proporcja 1 : \(ratio.formatted())", value: $ratio, in: 0.5...10, step: 0.5)
                LabeledContent("Mąka", value: "\(flour.formatted()) g")
                LabeledContent("Woda", value: "\((flour * starter.hydration / 100).formatted()) g")
                Button("Dokarmiłem teraz") { starter.feedings.append(Feeding()) }
            }
            Section("Historia") {
                ForEach(starter.feedings.reversed()) { feeding in
                    VStack(alignment: .leading) {
                        Text(feeding.date.formatted())
                        if let hours = feeding.hoursToPeak {
                            Text("Szczyt po \(hours.formatted(.number.precision(.fractionLength(1)))) h").foregroundStyle(.secondary)
                        } else {
                            Button("Ma szczyt teraz") {
                                if let i = starter.feedings.firstIndex(where: { $0.id == feeding.id }) {
                                    starter.feedings[i].hoursToPeak = max(0.1, Date.now.timeIntervalSince(feeding.date) / 3600)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(starter.name)
    }
}
