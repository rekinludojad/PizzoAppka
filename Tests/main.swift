import Foundation

func check(_ ok: Bool, _ message: String) {
    if !ok { print("BŁĄD: \(message)"); exit(1) }
}

var r = Recipe.prego
let grams = r.ingredients().map(\.grams)
check(abs(grams.reduce(0, +) - 26095) < 0.001, "suma PREGO")
for (got, want) in zip(grams, [10905.4, 4673.7, 9814.8, 467.4, 233.7]) {
    check(abs(got - want) <= 0.11, "składnik \(got) != \(want)")
}
r.balls = 170
check(abs(r.ingredients().map(\.grams).reduce(0, +) - 52190) < 0.001, "skalowanie")
r.flours[0].share = 60
check(r.ingredients().isEmpty, "mieszanka inna niż 100%")
print("Testy OK")

var big = Recipe.prego
big.balls = 5000
check(abs(big.ingredients().map(\.grams).reduce(0, +) - 1535000) < 0.001, "bardzo duża partia")

var f = Recipe.prego
f.yeast = 0.1
let model = Fermentation(recipe: f, calibration: 1)
check(model.speed(4) < model.speed(24), "zimno spowalnia")
let start = Date(timeIntervalSince1970: 0)
let warm = model.curve([Event(stage: .rest, start: start, temp: 24, minutes: 0)], doughTemp: 24, until: start + 86400)
let peak = warm.first { $0.progress >= 1 }!.date.timeIntervalSince(start) / 3600
check(peak > 14 && peak < 17, "szczyt odniesienia: \(peak) h")
print("Fermentacja OK")

var z = Recipe.prego
z.starter = 20
check(abs(z.ingredients().map(\.grams).reduce(0, +) - 26095) < 0.001, "suma z zakwasem")
z.starterHydration = 50
z.hydration = 5
check(z.ingredients().isEmpty, "zakwas ma więcej wody niż receptura")
print("Zakwas OK")

let y = Fermentation.suggestYeast(Recipe.prego, calibration: 1, room: 2, fridge: 22, temper: 3, fridgeTemp: 4, roomTemp: 23)
check(y != nil && y! > 0.05 && y! < 0.5, "dobór drożdży: \(String(describing: y))")
print("Dobór drożdży OK")


var invalid = Recipe.prego
invalid.ballWeight = .infinity
check(!invalid.isValid, "nieskończona waga kulki odrzucona")
invalid = Recipe.prego
invalid.starterHydration = .infinity
check(!invalid.isValid, "nieskończona hydratacja zakwasu odrzucona")
invalid = Recipe.prego
invalid.flours[0].share = .nan
check(!invalid.isValid, "NaN w udziale mąki odrzucone")
print("Walidacja danych OK")
