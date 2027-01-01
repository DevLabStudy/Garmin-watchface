# Garmin Connect IQ Store Listing — DARKTECH Watch Face

> Ready-to-paste copy and metadata for the **Garmin Connect IQ Developer Portal**.  
> Target release: **v1.0.0** · Supported devices: **192** (per latest `.iq` export)

---

## Metadata, Category & Tags

- **App Name:** `DARKTECH Watch Face` (manifest `AppName`: `DARKTECHWATCHFACE`)
- **App Type:** `Watch Face`
- **Primary Category:** `Watch Faces` (Clock / Digital)
- **Secondary Tags / Keywords:** `dark tech`, `tactical`, `minimal`, `hud`, `digital`, `fitness`, `battery`, `steps`, `heart rate`, `instinct`, `amoled`, `mip`
- **Price:** `Free` (with optional Pro license key unlock)
- **Supported Devices:** `192` Garmin models (MIP & AMOLED round, Venu Sq rectangular, Instinct monochrome subscreen series)
- **Version:** `1.0.0`

---

## Short Description (EN)

> *Max ~100–140 chars for store summary card*

Tactical Dark Tech digital watch face with clean HUD dividers, dual progress arcs/bars, HR, calories, steps, and dedicated Instinct 2 layout.

## Krótki opis (PL)

Taktyczna tarcza cyfrowa Dark Tech z czytelnym układem HUD, łukami/paskami postępu baterii i kroków, tętnem, kaloriami oraz dedykowanym widokiem dla Instinct 2.

---

## Full Description (EN)

**DARKTECH Watch Face** is a lightweight, high-contrast digital watch face engineered for readability, low memory footprint, and consistent geometry across **192 Garmin watches** — from round MIP and AMOLED displays (Fenix, Epix, Forerunner, Venu) to rectangular screens (Venu Sq) and monochrome subscreen watches (Instinct 2 / 2S / 2X).

### Key Features
- **Crisp Digital Time:** Centered 12h/24h clock (follows system setting) with optional leading zero.
- **Cohesive Dark Tech Palette:** Pure white time, cool slate gray (`#8A94A6`) labels and date, subtle dark dividers (`#262B33`), and cyan (`#00D4FF`) active indicators. Battery turns red (`#FF3B30`) only when below 20%.
- **Battery & Step Progress:**
  - **Round screens:** Dual perimeter `drawArc` progress segments — battery level along the top arc, daily step goal along the bottom arc.
  - **Rectangular screens (Venu Sq):** Clean top battery bar and bottom step-goal bar.
  - **Instinct series (monochrome + subscreen):** Dedicated tactical HUD with circular subscreen progress ring, large time, and crisp `STEPS` / `HR` columns.
- **Essential Daily Metrics:** Heart rate (`HR`), active calories (`KCAL`), steps (`STEPS`), battery percentage, and Bluetooth connection indicator. Unavailable heart rate displays a neutral `--` instead of distracting alerts.
- **Free & Optional Pro Customization:**
  - **Free:** Leading zero toggle, date format (`21 DEC` or `MON 21`), and progress arc/bar toggle.
  - **Pro (via license key):** Dark/Light theme, customizable data slots (Steps, HR, Battery %, Calories, Distance, Altitude), progress source (Steps or Battery), subscreen field (Battery, HR, Notifications, Empty), and Tactical vs. Minimal layout.

### Permissions & Privacy
- Uses `Background` and `Communications` permissions **solely** for optional Pro license key verification.
- No health, activity, GPS, or personal data is collected or transmitted. If no license key is entered, background verification remains inactive.

---

## Pełny opis (PL)

**DARKTECH Watch Face** to lekka, kontrastowa tarcza cyfrowa zaprojektowana z myślą o maksymalnej czytelności, niskim zużyciu pamięci oraz dopracowanym układzie na **192 zegarkach Garmin** — od okrągłych ekranów MIP i AMOLED (Fenix, Epix, Forerunner, Venu), przez prostokątne (Venu Sq), aż po monochromatyczne wyświetlacze z wycięciem w rogu (Instinct 2 / 2S / 2X).

### Główne funkcje
- **Czytelny czas cyfrowy:** Zegar 12h/24h (zgodny z ustawieniami zegarka) z opcjonalnym zerem wiodącym.
- **Spójna paleta Dark Tech:** Biała godzina, chłodna szarość (`#8A94A6`) dla daty i etykiet, ciemnoszare linie podziału (`#262B33`) oraz cyjanowy akcent (`#00D4FF`) dla aktywnych wskaźników. Czerwony alarm włącza się wyłącznie poniżej 20% baterii.
- **Wizualizacja postępu baterii i kroków:**
  - **Ekrany okrągłe:** Dwa cienkie łuki postępu przy krawędzi — poziom baterii u góry oraz cel kroków na dole.
  - **Ekrany prostokątne (Venu Sq):** Cienki pasek baterii u góry i pasek postępu kroków na dole.
  - **Seria Instinct (ekran z wycięciem):** Dedykowany układ HUD z pierścieniem postępu w okienku subscreen, dużym zegarem i wyraźnymi kolumnami `STEPS` oraz `HR`.
- **Kluczowe metryki dzienne:** Tętno (`HR`), kalorie (`KCAL`), kroki (`STEPS`), poziom baterii oraz status połączenia Bluetooth. Brak odczytu tętna wyświetla neutralne `--`.
- **Ustawienia Free i opcjonalne Pro:**
  - **Free:** Zero wiodące w godzinie, format daty (`21 DEC` lub `MON 21`), włączanie/wyłączanie łuków i pasków postępu.
  - **Pro (klucz licencyjny):** Motyw ciemny/jasny, konfiguracja pól danych (kroki, tętno, bateria, kalorie, dystans, wysokość), źródło paska postępu, zawartość subscreen oraz układ Tactical / Minimal.

### Uprawnienia i prywatność
- Uprawnienia `Background` i `Communications` służą **wyłącznie** do opcjonalnej weryfikacji klucza licencji Pro.
- Żadne dane zdrowotne, aktywność ani lokalizacja nie są zbierane ani wysyłane poza zegarek. Bez wpisanego klucza proces w tle jest wyłączony.

---

## What's New — v1.0.0

**EN:**
- Initial public release (`v1.0.0`) supporting **192 Garmin devices** across round (MIP/AMOLED), rectangular (`Venu Sq`), and monochrome subscreen (`Instinct 2`) form factors.
- Cohesive Dark Tech color palette (`#00D4FF` cyan accent, `#8A94A6` labels, `#262B33` structural dividers, red battery warning only below 20%).
- Dual perimeter progress arcs on round watches, top/bottom progress bars on Venu Sq, and clean `HR` / `STEPS` spacing on Instinct 2.
- Free settings + optional Pro license key verification via background service.

**PL:**
- Pierwsze wydanie publiczne (`v1.0.0`) wspierające **192 urządzenia Garmin** (ekrany okrągłe MIP/AMOLED, prostokątne `Venu Sq` oraz monochromatyczne `Instinct 2`).
- Spójna paleta Dark Tech (cyjanowy akcent `#00D4FF`, szare etykiety `#8A94A6`, linie podziału `#262B33`, ostrzeżenie baterii na czerwono wyłącznie poniżej 20%).
- Podwójne łuki postępu na ekranach okrągłych, paski postępu na Venu Sq oraz poprawione odstępy `HR` / `STEPS` na Instinct 2.
- Podstawowe ustawienia Free oraz opcjonalna weryfikacja klucza Pro w tle.

---

## Pre-Submit Checklist

- [ ] **Export `.iq`:** Run `./store/build-store.sh` with the production `developer_key.der` and confirm **192 devices** compile cleanly into `store/build/Garmin-watchface.iq`.
- [ ] **Verify Version:** Confirm version is set to `1.0.0` in the Connect IQ Developer Portal release form.
- [ ] **Upload Screenshots:** Attach verified simulator captures (e.g., `fenix7.png`, `venusq.png`, `instinct2.png`, `fr265.png`).
- [ ] **Paste Descriptions & What's New:** Copy EN & PL short/full descriptions and `v1.0.0` release notes above.
- [ ] **Set Category & Tags:** Select **Watch Faces**, price **Free**, and add relevant search tags.
- [ ] **Privacy & Permissions Disclosure:** Add Privacy Policy URL and note that `Background` + `Communications` are used only for optional Pro license verification.
- [ ] **Final Preview & Submit:** Check icon rendering, device count (192), and compliance declarations, then click **Submit**.
