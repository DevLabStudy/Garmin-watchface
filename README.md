# DARKTECH Watch Face dla zegarków Garmin

> **Wersja testowa (`v1.0.0-beta`)** — pierwsze publiczne wydanie testowe. Wszystkie opcje personalizacji są odblokowane do testów. Jeśli zauważysz błąd na swoim zegarku, zgłoś go w zakładce **Issues**.

Nowoczesna, taktyczna tarcza zegarka dla urządzeń Garmin, łącząca czytelny cyfrowy czas z najważniejszymi metrykami dziennymi i dedykowanym układem HUD dla serii Instinct.

## Funkcje

- Wyraźny, czytelny zegar cyfrowy z opcjonalnym zerem wiodącym
- Konfigurowalny format daty
- Poziom baterii oraz pasek postępu (kroki lub bateria)
- Licznik kroków, tętno, powiadomienia, kalorie, dystans i wysokość w polach danych
- Dedykowany **taktczny HUD** z dużym zegarem i wyraźnymi etykietami na wyświetlaczach **Instinct**
- Wybór motywu (ciemny / jasny) oraz układu (Tactical / Minimal)
- Ostre, wektorowe ikony `LauncherIcon` dopasowane do rozdzielczości każdego zegarka (w tym 1-bitowa ikona o wysokim kontraście dla serii Instinct)

## Obsługiwane zegarki

Tarcza wspiera ponad 120 modeli zegarków Garmin, w tym m.in.:
- **Instinct**: Instinct 2, Instinct 2S / Solar, Instinct 2X, Instinct 3, Instinct E, Instinct Crossover
- **Fenix**: cała seria Fenix 5 (`fenix5`, `fenix5s`, `fenix5x`, `fenix5plus`, `fenix5splus`, `fenix5xplus`), Fenix 6, Fenix 7, Fenix 8, Fenix 9, Fenix E
- **Forerunner**: 55, 165, 170, 245, 255, 265, 570, 645, 745, 935, 945, 955, 965, 970
- **Venu / Vivoactive / MARQ / Epix / Descent / Approach / D2 / Enduro**

## Instalacja wersji testowej (Sideload `.prg`)

1. Pobierz plik `.prg` (np. `DARKTECH_instinct2s.prg` dla Instinct 2S) z sekcji **Releases**.
2. Podłącz zegarek Garmin kablem USB do komputera.
3. Skopiuj plik `.prg` do katalogu `GARMIN/APPS/` w pamięci zegarka.
4. Odłącz zegarek bezpiecznie od komputera i wybierz tarczę **DARKTECH** w ustawieniach tarczy zegarka.

> **Paczka `.iq`**: w wydaniu załączony jest również plik `Garmin-watchface.iq` przeznaczony do dystrybucji przez Garmin Connect IQ Store.

## Budowanie ze źródeł (`monkeyc`)

Wymagany jest **Garmin Connect IQ SDK** oraz własny klucz deweloperski (`developer_key.der`):

```bash
# Pojedynczy zegarek (np. Instinct 2S)
monkeyc -d instinct2s -f monkey.jungle -o bin/DARKTECH_instinct2s.prg -y D:/developer_key -w

# Paczka sklepowo-wydaniowa (.iq) dla wszystkich obsługiwanych zegarków
monkeyc -e -r -f monkey.jungle -o bin/Garmin-watchface.iq -y D:/developer_key -w
```

## Licencja

Copyright © 2026 **DevLabStudy**. Wszelkie prawa zastrzeżone (*All Rights Reserved* — szczegóły w pliku [LICENSE](LICENSE)).
