import SwiftUI

struct CompareView: View {
    var recipes: [Recipe]
    @State var a = 0
    @State var b = 0

    var body: some View {
        Form {
            picker("Pierwsza", $a)
            picker("Druga", $b)
            row("Kulki") { "\($0.balls) x \($0.ballWeight.formatted()) g" }
            row("Hydratacja") { "\($0.hydration.formatted())%" }
            row("Sól") { "\($0.salt.formatted())%" }
            row("Oliwa") { "\($0.oil.formatted())%" }
            row("Cukier") { "\($0.sugar.formatted())%" }
            row("Drożdże") { "\($0.yeast.formatted())% \($0.yeastType.lowercased())" }
            row("Zakwas") { "\(($0.starter ?? 0).formatted())%" }
            row("Mąki") { $0.flours.map { "\($0.name) \($0.share.formatted())%" }.joined(separator: "\n") }
        }
        .navigationTitle("Porównanie")
        .onAppear { b = max(0, recipes.count - 1) }
    }

    private func picker(_ title: String, _ selection: Binding<Int>) -> some View {
        Picker(title, selection: selection) {
            ForEach(recipes.indices, id: \.self) { Text(recipes[$0].name).tag($0) }
        }
    }

    private func row(_ title: String, _ value: (Recipe) -> String) -> some View {
        Section(title) {
            HStack(alignment: .top) {
                Text(value(recipes[a])).frame(maxWidth: .infinity, alignment: .leading)
                Text(value(recipes[b])).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
