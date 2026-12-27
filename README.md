# PizzApp

<p align="center">
  <strong>Pizza dough, fermentation and your whole process. In one place.</strong><br>
  Natywna aplikacja iOS + instalowalna aplikacja webowa PWA.
</p>

<p align="center">
  <a href="https://github.com/rekinludojad/PizzoAppka/actions/workflows/build-ios-ipa.yml"><img src="https://github.com/rekinludojad/PizzoAppka/actions/workflows/build-ios-ipa.yml/badge.svg?branch=main" alt="Build PizzApp IPA"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-111111?logo=apple" alt="iOS 17+">
  <img src="https://img.shields.io/badge/SwiftUI-native%20app-orange" alt="SwiftUI">
  <img src="https://img.shields.io/badge/PWA-offline%20ready-5A8F45" alt="PWA offline ready">
  <img src="https://img.shields.io/badge/language-Polish-white" alt="Polish">
</p>

PizzApp to narzędzie do planowania receptur, prowadzenia ciasta i kontrolowania fermentacji. Powstało z myślą o realnej pracy z ciastem: od gramatury składników, przez dobór mąki i zaczynu, aż po zapis kolejnych etapów, temperatur i czasu.

Projekt zawiera **dwie wersje aplikacji**:
- **Natywna aplikacja iOS** napisana w SwiftUI. To główna wersja projektu, z dziennikiem fermentacji, alarmami, Live Activity i widżetem.
- **PWA** uruchamiana w Safari i możliwa do dodania do ekranu początkowego. Działa lokalnie w przeglądarce i może pracować offline po pierwszym załadowaniu.

---

## Spis treści

- [Najważniejsze możliwości](#najważniejsze-możliwości)
- [Natywna aplikacja iOS](#natywna-aplikacja-ios)
- [Jak działa model fermentacji](#jak-działa-model-fermentacji)
- [PWA i GitHub Pages](#pwa-i-github-pages)
- [Budowanie IPA](#budowanie-ipa)
- [Struktura projektu](#struktura-projektu)
- [Prywatność i przechowywanie danych](#prywatność-i-przechowywanie-danych)
- [Ważna uwaga o prognozach](#ważna-uwaga-o-prognozach)

## Najważniejsze możliwości

### Receptury i kalkulator ciasta
- Przeliczanie składników na podstawie liczby porcji i gramatury kulki.
- Regulacja hydracji, soli, oliwy, cukru i ilości zaczynu.
- Gotowe punkty startowe dla różnych stylów: neapolitańskiego, rzymskiego, teglia, alla pala, sfincione i sycylijskiego.
- Obsługa mieszanek mąk i automatyczne przeliczanie udziałów.
- Obsługa drożdży świeżych, instant, aktywnego zakwasu 100% hydracji oraz Molino Grassi Lievito Madre.
- Przy zakwasie 100% hydracji kalkulator uwzględnia wodę i mąkę wniesione przez zaczyn.

### Mąki i wiedza
- Atlas mąk z informacjami o typie, młynie, kraju, sile i zastosowaniu.
- Karty mąk, filtry oraz praktyczne wskazówki doboru.
- Sekcja wiedzy o pracy z ciastem i rozwiązywaniu typowych problemów.

### Prowadzenie fermentacji
- Dziennik rzeczywistych etapów: wyrabianie, odpoczynek, kulkowanie, chłodzenie i ogrzewanie przed wypiekiem.
- Zapisywanie temperatur i czasu dla kolejnych etapów.
- Edycja zapisanych zdarzeń oraz podgląd całego przebiegu partii.
- Wykres fermentacji z rozróżnieniem zapisanych pomiarów i prognozy.
- Planowanie kolejnych etapów i porównanie planu z szacowanym oknem użycia ciasta.
- Historia partii i archiwizacja zakończonych nastawów.

### Alarmy i praca na iPhonie
- Timery oraz przypomnienia o zaplanowanych etapach.
- Integracja z systemowymi alarmami AlarmKit, jeśli urządzenie i uprawnienia na to pozwalają.
- Live Activity na ekranie blokady i obsługa Dynamic Island.
- Widżet procesu fermentacji.
- Interfejs zaprojektowany pod iPhone'a, z obsługą ograniczania animacji i ustawień dostępności.

---

## Natywna aplikacja iOS

Główna aplikacja jest napisana w **SwiftUI** i ma minimalną wersję **iOS 17.0**.

| Element | Informacje |
| --- | --- |
| Nazwa aplikacji | PizzApp |
| Bundle ID | `com.rekinludojad.pizzapp` |
| Język | Swift |
| Interfejs | SwiftUI |
| Live Activity / widżet | WidgetKit + ActivityKit |
| Alarmy | AlarmKit oraz lokalne powiadomienia |
| Dane | Lokalny zapis na urządzeniu |
| Minimalny system | iOS 17.0 |

Aplikacja nie wymaga logowania ani serwera do codziennej pracy. Receptura, aktywny proces i archiwum są przechowywane lokalnie. W ustawieniach można wyeksportować kopię danych do pliku JSON i później ją przywrócić.

## Jak działa model fermentacji

PizzApp nie opiera całej fermentacji na sztywnej regule typu „szczyt po 48 godzinach”. Model analizuje przebieg partii i dostępne dane, w tym:
- zapisane czasy i temperatury kolejnych etapów,
- temperaturę ciasta i otoczenia,
- rodzaj oraz dawkę zaczynu,
- hydrację i sól,
- właściwości wybranej mąki oraz tolerancję dłuższego prowadzenia.

Tempo fermentacji jest szacowane w kolejnych odcinkach czasu, z uwzględnieniem zmian temperatury. Przyszłe odcinki są prognozą opartą na aktualnym planie, a nie pomiarem. Wykres ma pomagać podejmować decyzje i obserwować trend, nie zastępować oceny ciasta.

## PWA i GitHub Pages

W katalogu głównym znajduje się wersja webowa. Można ją opublikować bezpośrednio przez GitHub Pages.

### Publikacja
1. Otwórz **Settings → Pages** w repozytorium.
2. W sekcji **Build and deployment** wybierz **Deploy from a branch**.
3. Ustaw gałąź `main` i katalog `/(root)`.
4. Kliknij **Save** i poczekaj na publikację.
5. Adres aplikacji pojawi się w sekcji Pages.

### Instalacja na iPhonie
1. Otwórz opublikowaną stronę w Safari.
2. Wybierz **Udostępnij → Dodaj do ekranu początkowego**.
3. Jeśli pojawi się taka opcja, włącz **Otwórz jako aplikację internetową**.
4. Potwierdź dodanie.

PWA korzysta z manifestu i service workera. Funkcje instalacji oraz cache offline wymagają HTTPS albo środowiska `localhost`. Dane wersji webowej są przechowywane lokalnie w przeglądarce i nie synchronizują się automatycznie z natywną aplikacją iOS.

---

## Budowanie IPA

Repozytorium ma workflow GitHub Actions, który buduje natywną aplikację na macOS. Nie trzeba mieć własnego Maca, aby uruchomić build w GitHub Actions.

### Automatyczne budowanie
1. Otwórz kartę **Actions** w repozytorium.
2. Wybierz workflow **Build PizzApp IPA**.
3. Możesz uruchomić go ręcznie przez **Run workflow**. Zmiany w katalogu `ios-app/` na gałęzi `main` również uruchamiają build.
4. Po zakończeniu otwórz konkretny run i pobierz artefakt **PizzApp-unsigned-IPA**.

[Otwórz workflow Build PizzApp IPA](https://github.com/rekinludojad/PizzoAppka/actions/workflows/build-ios-ipa.yml)

### Instalacja przez Signulous
Workflow tworzy **niepodpisany plik IPA**. To artefakt do dalszego podpisania, a nie gotowa aplikacja do bezpośredniej instalacji.

1. Pobierz `PizzApp-unsigned.ipa` na iPhone'a.
2. Zaimportuj plik do Signulous.
3. Podpisz aplikację zgodnie ze swoim kontem i metodą instalacji.
4. Zainstaluj podpisaną wersję na urządzeniu.

### Budowanie lokalne na Macu
Wymagane: Xcode 26 lub nowszy oraz XcodeGen.

```bash
brew install xcodegen
cd ios-app
zsh build-ipa.sh
```

Wynikowy plik pojawi się w:

```text
ios-app/build/PizzApp-unsigned.ipa
```

---

## Struktura projektu

```text
.
├── .github/
│   └── workflows/
│       └── build-ios-ipa.yml   # automatyczny build IPA
├── icons/                      # ikony PWA
├── ios-app/
│   ├── ActivityWidget/         # Live Activity
│   ├── Assets.xcassets/        # grafiki i App Icon
│   ├── Sources/                # kod aplikacji SwiftUI
│   ├── Tests/                  # testy jednostkowe
│   ├── UITests/                # testy interfejsu
│   ├── WidgetExtension/        # rozszerzenie WidgetKit
│   ├── project.yml             # konfiguracja XcodeGen
│   └── build-ipa.sh            # skrypt budowania IPA
├── app.js                      # logika PWA
├── index.html                  # punkt wejścia PWA
├── manifest.webmanifest        # konfiguracja instalacji PWA
├── styles.css                  # style PWA
└── sw.js                       # service worker i cache offline
```

## Prywatność i przechowywanie danych

- Natywna aplikacja nie wymaga konta, backendu ani połączenia z internetem do podstawowej pracy.
- Receptury, pomiary, aktywna partia i archiwum pozostają na urządzeniu.
- Kopię danych można wyeksportować i przywrócić z pliku JSON.
- Dane natywnej aplikacji i dane PWA są oddzielne. Nie ma obecnie automatycznej synchronizacji między nimi.

## Ważna uwaga o prognozach

Czas fermentacji zależy od mąki, temperatury, zaczynu, dawki, hydracji, sposobu prowadzenia i kondycji ciasta. Wartości W oraz zalecenia producentów są przypisywane do konkretnych produktów, jeśli są dostępne. Gdy brakuje danych producenta, kalkulator może używać jawnie oznaczonego punktu startowego.

Prognoza szczytu i okna użycia jest **estymacją**, nie gwarancją. Zawsze porównuj ją z rzeczywistym wzrostem objętości, strukturą, zapachem i napięciem ciasta.

---

<p align="center">
  <strong>PizzApp</strong><br>
  Mieszaj. Obserwuj. Prowadź ciasto świadomie.
</p>
