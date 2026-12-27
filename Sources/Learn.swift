import SwiftUI

struct Lesson: Identifiable {
    var id: String { title }
    let title: String
    let how: String
    let why: String
    let mistake: String
}

enum Knowledge {
    static let steps: [Lesson] = [
        Lesson(title: "Procenty piekarskie", how: "Mąka to 100%. Wszystko inne liczysz względem jej masy: 63% hydratacji to 630 g wody na 1 kg mąki.", why: "Recepturę można skalować na dowolną liczbę kulek bez zmiany charakteru ciasta.", mistake: "Liczenie procentów od masy całego ciasta."),
        Lesson(title: "Autoliza", how: "Wymieszaj mąkę z większością wody i odstaw na 20–60 minut. Drożdże i sól dodaj później.", why: "Mąka się nawadnia, gluten zaczyna się tworzyć sam, a ciasto staje się bardziej rozciągliwe i wymaga krótszego wyrabiania.", mistake: "Bardzo długa autoliza mocnej lub ciepłej masy może ją nadmiernie rozluźnić."),
        Lesson(title: "Wyrabianie", how: "Rozpuść drożdże, stopniowo łącz mąkę z wodą, potem dodaj sól, a oliwę na końcu. Resztę wody wlewaj cienkim strumieniem. Skończ, gdy ciasto jest gładkie i odchodzi od dzieży.", why: "Rozwinięty gluten zatrzymuje gaz. Tłuszcz dodany za wcześnie utrudnia nawodnienie mąki.", mistake: "Przegrzanie i porwanie ciasta przez zbyt długą pracę na wysokich obrotach."),
        Lesson(title: "Temperatura ciasta", how: "Celuj w 22–24 °C. Temperatura wody = 3 × temperatura docelowa − (mąka + otoczenie + tarcie). Tarcie wyznacz na swoim mikserze: 3 × temperatura gotowego ciasta − (mąka + otoczenie + woda).", why: "Kilka stopni wyraźnie zmienia tempo fermentacji. Powtarzalna temperatura to powtarzalne kulki.", mistake: "Stała temperatura wody latem i zimą."),
        Lesson(title: "Odpoczynek i kulkowanie", how: "Po wyrabianiu przykryj masę. Potem dziel na równe porcje i zamykaj kulkę od spodu, napinając powierzchnię.", why: "Odpoczynek rozluźnia gluten i startuje fermentację. Napięta kulka równo rośnie i trzyma gaz.", mistake: "Nieszczelny spód, rwanie ciasta i nierówna waga."),
        Lesson(title: "Zimna fermentacja", how: "Zamknięte kuwety trzymaj w 3–6 °C i zostaw kulkom miejsce na rozrost.", why: "Drożdże zwalniają, a enzymy dalej pracują, co buduje smak i ułatwia planowanie produkcji.", mistake: "Ciepłe kuwety ułożone ciasno jedna na drugiej stygną godzinami."),
        Lesson(title: "Temperowanie", how: "Wyjmij kulki zwykle 2–4 godziny przed wypiekiem, zależnie od temperatury sali.", why: "Ciepłe ciasto łatwiej się rozciąga i lepiej rośnie w piecu.", mistake: "Rozciąganie prosto z lodówki: ciasto się kurczy i rwie."),
        Lesson(title: "Rozciąganie", how: "Dociskaj palcami od środka na zewnątrz, zostawiając brzeg. Potem rozciągaj dłońmi i obracaj.", why: "Gaz przechodzi do brzegu i tworzy cornicione.", mistake: "Wałek, który wyciska gaz."),
        Lesson(title: "Wypiek", how: "Piec do pizzy: około 430–485 °C przez 60–90 s. Piekarnik domowy: maksimum, mocno nagrzany kamień lub stal, zwykle 5–8 minut.", why: "Szybkie oddanie ciepła daje wyrośnięty brzeg i wilgotny środek. Przy długim wypieku trochę cukru lub słodu i oliwy pomaga w kolorze i miękkości.", mistake: "Blady spód od niedogrzanej podłogi albo spalony przez cukier w bardzo gorącym piecu.")
    ]

    static let ingredients: [Lesson] = [
        Lesson(title: "Hydratacja", how: "58–62% łatwe w pracy, 63–68% lżejszy brzeg, powyżej 70% głównie pizza w blasze.", why: "Więcej wody daje bardziej otwartą strukturę, ale potrzebuje mocniejszej mąki i wprawy.", mistake: "Podnoszenie hydratacji bez zmiany mąki i techniki."),
        Lesson(title: "Sól", how: "Zwykle 2,5–3% mąki.", why: "Daje smak, wzmacnia gluten i spowalnia fermentację.", mistake: "Nierówne rozprowadzenie soli w masie."),
        Lesson(title: "Drożdże i zakwas", how: "Świeże, instant i suche aktywne mają różną moc. Zakwas i lievito madre muszą być regularnie dokarmiane i użyte w formie.", why: "Mała ilość i długi czas dają kontrolę i smak. Zakwas dodaje kwasowość, ale działa mniej przewidywalnie.", mistake: "Zamiana rodzaju drożdży gram za gram."),
        Lesson(title: "Oliwa i cukier", how: "Oliwa zwykle 0–3%, cukier lub słód 0–2%. Klasyczna neapolitańska nie zawiera żadnego z nich.", why: "Oliwa zmiękcza, cukier przyspiesza rumienienie.", mistake: "Cukier w cieście do bardzo gorącego pieca.")
    ]

    static let flours: [(name: String, type: String, w: String, protein: String, use: String)] = [
        ("Caputo Pizzeria Blue", "00", "260–280", "12,5%", "Klasyczna neapolitańska, praca na co dzień, krótsze i średnie fermentacje."),
        ("Caputo Saccorosso (Cuoco)", "00", "300–320", "13%", "Mocniejsza, do długiej zimnej fermentacji i wyższej hydratacji."),
        ("Caputo Nuvola", "0", "270–290", "12,5%", "Lekkie ciasto z wysokim, otwartym brzegiem."),
        ("Caputo Nuvola Super", "0", "320–340", "13,5%", "Bardzo wysoka hydratacja, prefermenty, długie dojrzewanie.")
    ]

    static let problems: [(String, String)] = [
        ("Ciasto się kurczy", "Za krótki odpoczynek lub zbyt zimne. Daj mu więcej czasu pod przykryciem."),
        ("Rwie się", "Słabo rozwinięty gluten, przefermentowanie albo za słaba mąka do planu."),
        ("Płaski brzeg", "Niedofermentowanie, przefermentowanie lub wyciśnięty gaz."),
        ("Bardzo lepkie i kwaśne", "Zwykle przefermentowanie: mniej drożdży, chłodniej lub krócej."),
        ("Surowy środek", "Za dużo mokrych dodatków, za gruby środek lub za zimna podłoga pieca.")
    ]
}

struct LearnView: View {
    var body: some View {
        NavigationStack {
            List {
                section("Ciasto krok po kroku", Knowledge.steps)
                section("Składniki", Knowledge.ingredients)
                Section("Mąki Caputo") {
                    ForEach(Knowledge.flours, id: \.name) { flour in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(flour.name).font(.headline)
                            Text("Typ \(flour.type), W \(flour.w), białko \(flour.protein)").foregroundStyle(.orange)
                            Text(flour.use)
                        }
                    }
                    Text("W mówi o sile mąki. Parametry sprawdź na swoim worku, bo producent może je zmieniać.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Coś poszło nie tak?") {
                    ForEach(Knowledge.problems, id: \.0) { problem, fix in
                        DisclosureGroup(problem) { Text(fix) }
                    }
                }
            }
            .navigationTitle("Nauka")
        }
    }

    private func section(_ title: String, _ lessons: [Lesson]) -> some View {
        Section(title) {
            ForEach(lessons) { lesson in
                NavigationLink(lesson.title) {
                    List {
                        Section("Jak") { Text(lesson.how) }
                        Section("Dlaczego tak") { Text(lesson.why) }
                        Section("Częsty błąd") { Text(lesson.mistake) }
                    }
                    .navigationTitle(lesson.title)
                }
            }
        }
    }
}
