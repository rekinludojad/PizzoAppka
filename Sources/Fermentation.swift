import Foundation

enum Stage: String, Codable, CaseIterable {
    case autolyse = "Autoliza", knead = "Wyrabianie", rest = "Odpoczynek na blacie", balling = "Kulkowanie", room = "Kulki poza lodówką",
         fridge = "Kulki w lodówce", temper = "Temperowanie przed wypiekiem", bake = "Wypiek"
    var defaults: (temp: Double, minutes: Int) {
        switch self {
        case .autolyse: (22, 30)
        case .knead: (23, 15)
        case .rest: (23, 60)
        case .balling: (23, 30)
        case .room: (23, 60)
        case .fridge: (4, 1440)
        case .temper: (22, 180)
        case .bake: (23, 0)
        }
    }
}

struct Event: Codable, Identifiable, Equatable {
    var id = UUID()
    var stage: Stage
    var start: Date
    var temp: Double
    var minutes: Int
}

/// Model szacunkowy. 1,0 = przewidywany szczyt.
/// Temperatura: model kardynalny Rosso (min -5, optimum 32, maks. 45 °C), dobór parametrów przybliżony.
/// Odniesienie: 0,1% świeżych drożdży, 24 °C, ok. 15 h. Kalibruj na własnych wypiekach.
struct Fermentation {
    var recipe: Recipe
    var calibration: Double

    private func rosso(_ t: Double) -> Double {
        let (low, opt, high) = (-5.0, 32.0, 45.0)
        guard t > low, t < high else { return 0 }
        let top = (t - high) * (t - low) * (t - low)
        let inner: Double = (opt - low) * (t - opt) - (opt - high) * (opt + low - 2 * t)
        return top / ((opt - low) * inner)
    }

    /// Postęp na godzinę przy danej temperaturze ciasta.
    func speed(_ temp: Double) -> Double {
        let factor: Double = recipe.yeastType == "Instant" ? 3 : recipe.yeastType == "Suche aktywne" ? 2.5 : 1
        let sour: Double = (recipe.starter ?? 0) * 0.01 * (recipe.starterActivity ?? 100) / 100
        let yeast = pow((recipe.yeast * factor + sour) / 0.1, 0.8)
        let salt = max(0.5, 1 - 0.08 * (recipe.salt - 2.8))
        let water = min(1.2, max(0.85, 1 + 0.01 * (recipe.hydration - 63)))
        let sugar = recipe.sugar > 5 ? max(0.6, 1 - 0.04 * (recipe.sugar - 5)) : 1
        return calibration * yeast * salt * water * sugar * rosso(temp) / rosso(24) / 14
    }

    /// Krok 10 minut. Duża masa stygnie wolniej niż kulki. Pierwsza godzina to rozruch drożdży.
    func curve(_ events: [Event], doughTemp: Double, until: Date) -> [(date: Date, progress: Double, temp: Double)] {
        guard let first = events.first else { return [] }
        var date = first.start, temp = doughTemp, progress = 0.0, hours = 0.0
        var points = [(date: date, progress: progress, temp: temp)]
        let bulkTau = min(6, max(1.5, 1.2 * pow(recipe.total / 1000, 1.0 / 3)))
        while date < until {
            let event = events.last { $0.start <= date } ?? first
            let bulk = [Stage.autolyse, .knead, .rest].contains(event.stage)
            temp += (event.temp - temp) * (1 - exp(-1 / (6 * (bulk ? bulkTau : 1.5))))
            if event.stage != .autolyse {
                progress += speed(temp) * (1 - exp(-(hours + 1.0 / 12))) / 6
                hours += 1.0 / 6
            }
            date += 600
            points.append((date, progress, temp))
        }
        return points
    }

    /// Ilość drożdży (% mąki), przy której szczyt wypada na końcu planu. nil = plan poza zakresem.
    static func suggestYeast(_ recipe: Recipe, calibration: Double, room: Double, fridge: Double, temper: Double, fridgeTemp: Double, roomTemp: Double) -> Double? {
        let start = Date(timeIntervalSince1970: 0)
        let cold = start + room * 3600, out = cold + fridge * 3600, end = out + temper * 3600
        let events = [Event(stage: .rest, start: start, temp: roomTemp, minutes: 0),
                      Event(stage: .fridge, start: cold, temp: fridgeTemp, minutes: 0),
                      Event(stage: .temper, start: out, temp: roomTemp, minutes: 0)]
        func result(_ yeast: Double) -> Double {
            var r = recipe
            r.yeast = yeast
            return Fermentation(recipe: r, calibration: calibration).curve(events, doughTemp: roomTemp, until: end).last?.progress ?? 0
        }
        guard end > start, result(0) < 1, result(3) >= 1 else { return nil }
        var low = 0.0, high = 3.0
        for _ in 0..<30 {
            let mid = (low + high) / 2
            if result(mid) < 1 { low = mid } else { high = mid }
        }
        return (high * 1000).rounded() / 1000
    }
}
