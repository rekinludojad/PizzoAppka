# PizzApp

Natywna aplikacja iOS w SwiftUI do planowania produkcji ciasta, fermentacji i pracy z recepturami.

## Build IPA

Repozytorium zawiera workflow GitHub Actions w `.github/workflows/ipa.yml`. Po wypchnięciu źródeł workflow uruchamia testy obliczeń i buduje `PizzaLab-unsigned.ipa` na runnerze macOS. Artefakt jest niepodpisany i wymaga podpisania przed instalacją na iPhonie.

## Struktura

- `Sources/` aplikacja SwiftUI i logika
- `Widget/` rozszerzenie WidgetKit
- `Shared/` wspólne modele Live Activity
- `Tests/` testy silnika ciasta i fermentacji
- `project.yml` konfiguracja XcodeGen
