# HÜ 2026-10-21 — Themen & Fragestellungen

Quelle: `GRG-PMM/Projekte/fragestellungen-statistik/` (insbesondere `km9a.md`)

## Thema 1: Versuchsplanung — Bohnen-Faktorexperiment (km9a, F1)

Vier Dünger-Faktoren (Dung, Nitrochalk, Phosphor, Kalium) mit je zwei Stufen,
32 Parzellen (`daten/cochran-factorial.csv`).

**Frage an die Daten:** Welche Dünger-Faktoren erhöhen den Bohnenertrag
wirklich — und gibt es Wechselwirkungen, bei denen zwei Dünger zusammen mehr
(oder weniger) bringen als jeder für sich?
(`lm(yield ~ d * n * p * k)`, Interaktionsplots)

## Thema 2: Energie / Facility Management — Strompreise in Europa (km9a, F7 / km7, F1)

Halbjahres-Strompreise für Haushalte in allen EU-Ländern
(`daten/strompreise-eu-haushalte.csv`).

**Frage an die Daten:** Zahlen österreichische Haushalte signifikant mehr
für Strom als der EU-Durchschnitt — und welche Länder schwanken im Preis am
stärksten (wichtig für Energiebeschaffung)?
(EDA, t-Test, Boxplots)

## Thema 3: Klima — Wird es wärmer oder sind das nur Schwankungen? (klima-klimawandel, F-K1)

Globale Temperaturanomalien 1880–2025, NASA GISTEMP
(`daten/tempanomalien-global.csv`).

**Frage an die Daten:** Ist der Anstieg der globalen Temperatur seit 1880 ein
echter, signifikanter Trend — und um wie viel °C pro 100 Jahre steigt sie?
(`lm(anomalie ~ jahr)`, `confint`, `geom_smooth`)
