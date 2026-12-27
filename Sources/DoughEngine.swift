import Foundation

struct Flour: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var share: Double
    var w: Double?
}

struct Revision: Codable, Equatable {
    var date: Date
    var recipe: Recipe
}

struct Recipe: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var balls: Int
    var ballWeight: Double
    var hydration: Double
    var salt: Double
    var oil: Double
    var sugar: Double
    var yeast: Double
    var yeastType: String
    var flours: [Flour]
    var history: [Revision]?
    var starter: Double?
    var starterHydration: Double?
    var starterActivity: Double?

    static let prego = Recipe(name: "PREGO", balls: 85, ballWeight: 307, hydration: 63, salt: 3, oil: 1.5,
        sugar: 0, yeast: 0, yeastType: "Świeże",
        flours: [Flour(name: "Caputo Pizzeria Blue", share: 70), Flour(name: "Caputo Saccorosso", share: 30)])

    /// Próg ostrzeżenia zależny od średniej siły mąk (założenie do weryfikacji).
    var overproofLimit: Double {
        guard !flours.isEmpty, flours.allSatisfy({ ($0.w ?? 0) > 0 }) else { return 1.15 }
        let w = flours.reduce(0) { $0 + ($1.w ?? 0) * $1.share / 100 }
        return w >= 300 ? 1.25 : w < 250 ? 1.05 : 1.15
    }

    var total: Double { Double(balls) * ballWeight }

    var isValid: Bool {
        guard balls > 0, balls <= 100_000, ballWeight.isFinite, ballWeight > 0,
              total.isFinite, total <= 1_000_000_000, !flours.isEmpty else { return false }
        let starterValue = starter ?? 0
        let starterHydrationValue = starterHydration ?? 100
        let starterActivityValue = starterActivity ?? 100
        guard starterValue.isFinite, (0...100).contains(starterValue),
              starterHydrationValue.isFinite, starterHydrationValue >= 0,
              starterActivityValue.isFinite, starterActivityValue >= 0,
              starterWater.isFinite, starterWater <= hydration else { return false }
        let percents: [Double] = [hydration, salt, oil, sugar, yeast] + flours.map(\.share)
        guard percents.allSatisfy({ $0.isFinite && $0 >= 0 }),
              flours.allSatisfy({ flour in guard let w = flour.w else { return true }; return w.isFinite }) else { return false }
        let shares: Double = flours.reduce(0.0) { $0 + $1.share }
        return shares.isFinite && abs(shares - 100) < 0.001
    }

    /// Woda i mąka zawarte w zakwasie, w % całej mąki. Zakwas liczony jest jako % całej mąki.
    var starterFlour: Double { (starter ?? 0) / (1 + (starterHydration ?? 100) / 100) }
    var starterWater: Double { (starter ?? 0) - starterFlour }

    /// Masy w gramach z dokładnością 0,1 g; suma zawsze równa masie ciasta.
    func ingredients() -> [(name: String, grams: Double)] {
        guard isValid else { return [] }
        let flour = total / (100 + hydration + salt + oil + sugar + yeast) * 100
        var items = flours.map { ($0.name, (flour * (100 - starterFlour) / 100) * $0.share / 100) }
        for (name, percent) in [("Woda", hydration - starterWater), ("Zakwas", starter ?? 0), ("Sól", salt), ("Oliwa", oil), ("Cukier", sugar), ("Drożdże (\(yeastType.lowercased()))", yeast)] where percent > 0 {
            items.append((name, flour * percent / 100))
        }
        var tenths = items.map { Int(($0.1 * 10).rounded(.down)) }
        let missing = Int((total * 10).rounded()) - tenths.reduce(0, +)
        let order = items.indices.sorted { items[$0].1 * 10 - Double(tenths[$0]) > items[$1].1 * 10 - Double(tenths[$1]) }
        for i in order.prefix(max(0, missing)) { tenths[i] += 1 }
        return items.indices.map { (items[$0].0, Double(tenths[$0]) / 10) }
    }
}
