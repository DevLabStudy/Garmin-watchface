# DARKTECH Watch Face dla zegarków Garmin

Nowoczesna, taktyczna tarcza zegarka dla **192 urządzeń Garmin**, łącząca czytelny cyfrowy czas, spójną paletę Dark Tech oraz niskie zużycie pamięci. Obsługuje ekrany okrągłe (MIP i AMOLED), prostokątne (Venu Sq) oraz monochromatyczne z wycięciem w rogu (seria Instinct).

## Elementy i funkcje tarczy

| Element | Opis działania |
| :--- | :--- |
| **Czas (Clock)** | Główny zegar cyfrowy (12h/24h zgodnie z ustawieniami zegarka) w kolorze białym, z opcjonalnym zerem wiodącym. |
| **Data (Date)** | Wyświetlana w chłodnej szarości (`0x8A94A6`) nad godziną; obsługuje format `DD MON` (np. `21 DEC`) lub `DAY DD` (np. `MON 21`). |
| **Bateria i łuk/pasek baterii** | Procent naładowania + wskaźnik połączenia Bluetooth. Górny łuk (`drawArc`) na ekranach okrągłych lub górny pasek na Venu Sq pokazuje poziom baterii w kolorze cyjanu (`0x00D4FF`); poniżej **20%** zmienia kolor na czerwony (`0xFF3B30`). |
| **Tętno (`HR`)** | Bieżące tętno z czujnika zegarka. Gdy brak odczytu, wyświetla neutralne `--` w kolorze szarym. |
| **Spalone kalorie (`KCAL`)** | Dzienna liczba spalonych kalorii z `ActivityMonitor`. |
| **Kroki (`STEPS`) i łuk/pasek celu** | Dzienna liczba kroków oraz dolny łuk (`drawArc` na okrągłych ekranach) lub dolny pasek postępu (Venu Sq) obrazujący realizację dziennego celu kroków. |
| **Linie podziału (HUD)** | Cienkie, ciemnoszare linie (`0x262B33`) oddzielające godzinę od dolnych kolumn metryk dla zachowania przejrzystości. |

## Obsługa typów ekranów

- **Ekrany okrągłe (MIP i AMOLED — np. Fenix 7/8, Epix Pro, Forerunner 165/265/965, Venu 3):**  
  Dwa łuki postępu przy krawędzi (góra: bateria, dół: cel kroków), wyśrodkowana godzina i data, dwie dolne kolumny (`HR`, `KCAL`) oraz wskaźnik `STEPS` nad dolnym łukiem. W układzie *Tactical* (Pro) dodatkowo subtelne znaczniki godzinowe i kropka sekundnika podczas wybudzenia.
- **Ekrany prostokątne (Venu Sq / Venu Sq 2):**  
  Nagłówek z datą, statusem Bluetooth i baterią, cienki pasek baterii u góry, duży zegar na środku, dwie kolumny metryk poniżej linii podziału oraz `STEPS` z dolnym paskiem postępu.
- **Ekrany monochromatyczne z wycięciem (Instinct 2 / 2S / 2X / Crossover):**  
  Wysokokontrastowy układ 1-bitowy HUD: data po lewej, okrągły wykres postępu i wybrana metryka w wycięciu (subscreen), duży zegar na środku oraz dwie równe kolumny na dole (`STEPS` i `HR`).

## Konfiguracja (Free vs Pro)

- **Ustawienia Free:** zero wiodące w godzinie, format daty, widoczność łuków/pasków postępu, pole na klucz licencji Pro.
- **Ustawienia Pro (po wpisaniu ważnego klucza licencji):** motyw (ciemny / jasny), wybór pola w okienku subscreen, konfiguracja lewego i prawego dolnego pola (kroki, tętno, bateria, kalorie, dystans, wysokość), źródło paska postępu (kroki / bateria) oraz styl układu (*Tactical* / *Minimal*).

## Uprawnienia i usługi (`LicenseService`)

Plik [manifest.xml](manifest.xml) deklaruje dwa uprawnienia:
- **`Background`** oraz **`Communications`** — używane **wyłącznie** przez moduł [LicenseService.mc](source/LicenseService.mc) (`LicenseBackgroundDelegate`), który okresowo w tle wysyła żądanie HTTPS POST do funkcji weryfikującej klucz licencji Pro (`verify-license`).
- Jeśli użytkownik nie poda klucza licencji (`licenseKey`), zadanie w tle jest automatycznie wyłączane (`Background.deleteTemporalEvent()`). Tarcza nie wysyła żadnych danych zdrowotnych, kroków ani lokalizacji.

## Obsługiwane zegarki (192 modele)

Pełna lista urządzeń znajduje się w pliku [manifest.xml](manifest.xml) i obejmuje m.in. serie:
- **Fenix** (5, 6, 7, 8, 9, E), **Epix** (Gen 2 / Pro), **Enduro**, **MARQ**, **Descent**, **Approach**, **D2**
- **Forerunner** (55, 165, 170, 245, 255, 265, 570, 645, 745, 945, 955, 965, 970)
- **Venu** (Venu, Venu 2/3/4, Venu Sq / Sq 2, Venu X1) i **Vivoactive** (3/4/5/6)
- **Instinct** (2, 2S, 2X, 3, E, Crossover)

## Budowanie ze źródeł (`monkeyc`)

Wymagany jest **Garmin Connect IQ SDK** oraz klucz deweloperski (`developer_key.der`):

```bash
# Pojedynczy zegarek (np. Fenix 7, Venu Sq, Instinct 2S)
monkeyc -d fenix7 -f monkey.jungle -o bin/DARKTECH_fenix7.prg -y path/to/developer_key.der -w

# Paczka sklepowo-wydaniowa (.iq) dla wszystkich 192 urządzeń
monkeyc -e -r -f monkey.jungle -o store/build/Garmin-watchface.iq -y path/to/developer_key.der -w
```

Więcej informacji o procesie publikacji w Garmin Connect IQ Store znajduje się w [store/PUBLISHING.md](store/PUBLISHING.md) oraz [store/LISTING.md](store/LISTING.md).

## Licencja

Copyright © 2026 **DevLabStudy**. Wszelkie prawa zastrzeżone (*All Rights Reserved* — szczegóły w pliku [LICENSE](LICENSE)).
