import SwiftUI

struct FlourProfile: Codable, Identifiable, Equatable {
    var id = UUID()
    var name = ""
    var w = 0.0
    var protein = 0.0
    var notes = ""
}

@Observable final class FlourStore {
    static let shared = FlourStore()
    var flours: [FlourProfile] = [] { didSet { write() } }
    var error: String?
    private var canWrite = true
    private let url = URL.documentsDirectory.appending(path: "flours.json")

    private init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do { flours = try JSONDecoder().decode([FlourProfile].self, from: Data(contentsOf: url)) }
        catch { canWrite = false; self.error = "Nie udało się odczytać mąk. Plik pozostaje nienaruszony." }
    }

    func merge(_ incoming: [FlourProfile]) {
        flours += incoming.filter { item in !flours.contains { $0.id == item.id } }
    }

    private func write() {
        guard canWrite else { return }
        do { try JSONEncoder().encode(flours).write(to: url, options: .atomic) }
        catch { self.error = "Zapis mąk nieudany." }
    }
}

struct FloursView: View {
    @Bindable var store = FlourStore.shared

    var body: some View {
        List {
            if let error = store.error { Text(error).foregroundStyle(.red) }
            ForEach($store.flours) { $flour in
                NavigationLink(flour.name.isEmpty ? "Mąka bez nazwy" : flour.name) {
                    Form {
                        TextField("Nazwa", text: $flour.name)
                        LabeledContent("Siła W") { TextField("W", value: $flour.w, format: .number).keyboardType(.numberPad).multilineTextAlignment(.trailing) }
                        LabeledContent("Białko (%)") { TextField("%", value: $flour.protein, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                        TextField("Notatki: hydratacja, fermentacja, wrażenia", text: $flour.notes, axis: .vertical)
                    }
                    .navigationTitle("Mąka")
                }
            }
            .onDelete { store.flours.remove(atOffsets: $0) }
            Button("Dodaj własną mąkę") { store.flours.append(FlourProfile()) }
        }
        .navigationTitle("Moje mąki")
    }
}
