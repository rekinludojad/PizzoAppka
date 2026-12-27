import SwiftUI

@main
struct PizzaLabApp: App {
    var body: some Scene {
        WindowGroup { RootView().preferredColorScheme(.dark).tint(.orange) }
    }
}

struct RootView: View {
    @State private var batches = BatchStore()
    @State private var recipes = Store()
    @State private var tab = 0
    var body: some View {
        TabView(selection: $tab) {
            Tab("Start", systemImage: "house", value: 0) { HomeView(store: batches, recipes: recipes, tab: $tab) }
            Tab("Receptura", systemImage: "scalemass", value: 1) { ContentView(batches: batches, store: recipes) }
            Tab("Partie", systemImage: "timer", value: 2) { BatchList(store: batches) }
            Tab("Nauka", systemImage: "book", value: 3) { LearnView() }
        }
    }
}

@Observable final class Store {
    var recipes: [Recipe] = []
    var error: String?
    private var canWrite = true
    private let url = URL.documentsDirectory.appending(path: "recipes.json")

    init() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do { recipes = try JSONDecoder().decode([Recipe].self, from: Data(contentsOf: url)) }
        catch { canWrite = false; self.error = "Nie udało się odczytać receptur. Plik pozostaje nienaruszony." }
    }

    func save(_ recipe: Recipe) {
        var new = recipe
        new.history = nil
        if let i = recipes.firstIndex(where: { $0.id == recipe.id }) {
            var old = recipes[i]
            var past = old.history ?? []
            old.history = nil
            if old != new { past.append(Revision(date: .now, recipe: old)) }
            new.history = Array(past.suffix(20))
            recipes[i] = new
        } else {
            recipes.append(new)
        }
        write()
    }

    func merge(_ incoming: [Recipe]) -> Int {
        guard canWrite else { return 0 }
        let new = incoming.filter { item in !recipes.contains { $0.id == item.id } }
        recipes.append(contentsOf: new)
        write()
        return new.count
    }

    func delete(at offsets: IndexSet) { recipes.remove(atOffsets: offsets); write() }

    private func write() {
        guard canWrite else { return }
        do { try JSONEncoder().encode(recipes).write(to: url, options: .atomic); error = nil }
        catch { self.error = "Zapis nieudany: \(error.localizedDescription)" }
    }
}

struct ContentView: View {
    var batches: BatchStore
    @State private var started = false
    var store: Store
    @State private var recipe = Recipe.prego
    @FocusState private var typing: Bool

    var body: some View {
        NavigationStack {
            Form {
                if let error = store.error { Text(error).foregroundStyle(.red) }
                Section {
                    VStack(alignment: .leading) {
                        Text("\(recipe.total.formatted()) g").font(.system(size: 48, weight: .semibold, design: .rounded)).monospacedDigit()
                        Text("Łączna masa ciasta").foregroundStyle(.secondary)
                    }
                }
                Section("Składniki") {
                    if !recipe.isValid { Text("Sprawdź dane. Udziały mąk muszą dawać 100%.").foregroundStyle(.orange) }
                    ForEach(Array(recipe.ingredients().enumerated()), id: \.offset) { _, item in
                        LabeledContent(item.name, value: item.grams.formatted(.number.precision(.fractionLength(1))) + " g")
                    }
                }
                Section {
                    ForEach([(Stage.autolyse, "Rozpocznij autolizę"), (.knead, "Rozpocznij wyrabianie"), (.rest, "Zakończono wyrabianie")], id: \.0) { stage, title in
                        Button(title) { batches.start(recipe, at: stage); started = true }.disabled(!recipe.isValid)
                    }
                }
                ProductionTools(recipe: recipe)
                basics
                sourdough
                YeastPlanner(recipe: $recipe)
                flourSection
                saved
            }
            .navigationTitle("Receptura")
            .alert("Partia rozpoczęta", isPresented: $started) { Button("OK") {} } message: { Text("Znajdziesz ją w zakładce Partie.") }
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Gotowe") { typing = false } } }
        }
    }

    @ViewBuilder private var basics: some View {
                Section("Receptura") {
                    TextField("Nazwa", text: $recipe.name).focused($typing)
                    LabeledContent("Liczba kulek") {
                        TextField("Kulki", value: $recipe.balls, format: .number).keyboardType(.numberPad).focused($typing).multilineTextAlignment(.trailing)
                    }
                    field("Waga kulki (g)", $recipe.ballWeight)
                    field("Masa całkowita (g)", Binding(get: { recipe.total }, set: { mass in
                        guard mass > 0, recipe.ballWeight > 0 else { return }
                        recipe.balls = max(1, Int(min(1_000_000, (mass / recipe.ballWeight).rounded())))
                        recipe.ballWeight = mass / Double(recipe.balls)
                    }))
                    field("Hydratacja (%)", $recipe.hydration)
                    field("Sól (%)", $recipe.salt)
                    field("Oliwa (%)", $recipe.oil)
                    field("Cukier (%)", $recipe.sugar)
                    field("Drożdże (%)", $recipe.yeast)
                    Picker("Rodzaj drożdży", selection: $recipe.yeastType) {
                        ForEach(["Świeże", "Instant", "Suche aktywne"], id: \.self) { Text($0) }
                    }
                }
    }

    @ViewBuilder private var sourdough: some View {
                Section("Zakwas lub lievito madre") {
                    ForEach(StarterStore.shared.starters) { item in
                        Button("Użyj: \(item.name), aktywność \(item.activity.formatted())%") {
                            recipe.starterHydration = item.hydration
                            recipe.starterActivity = item.activity
                        }
                    }
                    field("Ilość (% mąki)", optional($recipe.starter, 0))
                    field("Hydratacja zakwasu (%)", optional($recipe.starterHydration, 100))
                    field("Aktywność (100 = typowa)", optional($recipe.starterActivity, 100))
                }
    }

    @ViewBuilder private var flourSection: some View {
                Section("Mąki (udział %, siła W)") {
                    ForEach($recipe.flours) { $flour in
                        HStack {
                            TextField("Nazwa mąki", text: $flour.name).focused($typing)
                            TextField("%", value: $flour.share, format: .number).keyboardType(.decimalPad).focused($typing).frame(width: 60).multilineTextAlignment(.trailing)
                            TextField("W", value: $flour.w, format: .number).keyboardType(.numberPad).focused($typing).frame(width: 50)
                        }
                    }
                    .onDelete { recipe.flours.remove(atOffsets: $0) }
                    Menu("Dodaj mąkę") {
                        ForEach(FlourStore.shared.flours.filter { !$0.name.isEmpty }) { item in
                            Button("Moja: \(item.name)") { recipe.flours.append(Flour(name: item.name, share: 0, w: item.w > 0 ? item.w : nil)) }
                        }
                        ForEach(flourNames, id: \.self) { name in
                            Button(name) { recipe.flours.append(Flour(name: name, share: 0, w: store.recipes.flatMap(\.flours).last(where: { $0.name == name })?.w ?? ["Caputo Pizzeria Blue": 270.0, "Caputo Saccorosso": 310, "Caputo Nuvola": 280, "Caputo Nuvola Super": 330][name])) }
                        }
                    }
                }
    }

    @ViewBuilder private var saved: some View {
                Section("Zapisane receptury") {
                    Button("Zapisz") { store.save(recipe) }.disabled(!recipe.isValid)
                    Button("Zapisz jako kopię") { recipe.id = UUID(); recipe.name += " kopia"; store.save(recipe) }.disabled(!recipe.isValid)
                    ForEach(store.recipes) { saved in Button(saved.name) { recipe = saved } }
                        .onDelete { store.delete(at: $0) }
                    if !store.recipes.isEmpty {
                        NavigationLink("Porównaj receptury") { CompareView(recipes: store.recipes) }
                    }
                }
                if let past = store.recipes.first(where: { $0.id == recipe.id })?.history, !past.isEmpty {
                    Section("Historia zmian (dotknij, aby wczytać)") {
                        ForEach(past.reversed(), id: \.date) { revision in
                            Button("\(revision.date.formatted()): hydratacja \(revision.recipe.hydration.formatted())%, \(revision.recipe.balls) kulek") { recipe = revision.recipe }
                        }
                    }
                }
    }

    private var flourNames: [String] {
        let builtIn = ["Caputo Pizzeria Blue", "Caputo Saccorosso", "Caputo Nuvola", "Caputo Nuvola Super", "Nowa mąka"]
        return builtIn + Set(store.recipes.flatMap(\.flours).map(\.name)).subtracting(builtIn).sorted()
    }

    private func optional(_ value: Binding<Double?>, _ fallback: Double) -> Binding<Double> {
        Binding(get: { value.wrappedValue ?? fallback }, set: { value.wrappedValue = $0 })
    }

    private func field(_ label: String, _ value: Binding<Double>) -> some View {
        LabeledContent(label) {
            TextField(label, value: value, format: .number).keyboardType(.decimalPad).focused($typing).multilineTextAlignment(.trailing)
        }
    }
}
