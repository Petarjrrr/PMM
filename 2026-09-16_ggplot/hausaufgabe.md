> **Kohortenfassung 5AHWIT** — adaptierte Kopie des Masters
> `unterricht/SA-01-datenvisualisierung-ggplot/hausaufgabe.md`.
> Änderungen nur hier, Master bleibt unangetastet.

# Hausaufgabe UE 1 — Daten visualisieren

Name: Petar Jerinic &nbsp;&nbsp;&nbsp; Abgabe: 2026-11-04 (nachgereicht)

R-Skript: [ggplot.R](ggplot.R)

**Lektüre:** R4DS 2e, [Kap. 1 Data visualization](https://r4ds.hadley.nz/data-visualize.html)
und [Kap. 2 Workflow: basics](https://r4ds.hadley.nz/workflow-basics.html) —
lies sie zuerst, die Aufgaben bauen darauf auf.

---

## 1. Setup + erstes Ritual

Installiere `tidyverse` und `palmerpenguins` (falls noch nicht geschehen) und
führe aus:

```r
library(tidyverse)
library(palmerpenguins)

glimpse(penguins)
```

- Wie viele Zeilen (Pinguine)? **344** &nbsp; Wie viele Spalten? **8**
- Welchen Typ hat `species`? **factor (`<fct>`, 3 Stufen)** &nbsp; `body_mass_g`? **integer (`<int>`)**

---

## 2. Die Einstiegsfrage nachbauen

Baue im **Skript** (nicht in der Konsole!) das Ziel-Bild aus der Stunde nach:

```r
ggplot(penguins,
       aes(x = flipper_length_mm, y = body_mass_g, color = species)) +
  geom_point() +
  labs(x = "Flossengröße (mm)", y = "Körpermasse (g)")
```

- Steigt die Körpermasse mit der Flossengröße für **alle drei Arten**? **Ja** — bei allen drei Arten positiver Zusammenhang (r ≈ 0,47 Adelie, 0,64 Chinstrap, 0,70 Gentoo).
- Welche Art ist am schwersten? **Gentoo** (Mittel ≈ 5076 g, Adelie und Chinstrap ≈ 3700 g)

---

## 3. Vorhersagen (ohne R — erst hinschreiben!)

**a)** Was unterscheidet diese beiden Zeilen im Ergebnis?

```r
ggplot(penguins, aes(x = species, y = body_mass_g)) + geom_point(color = "red")
ggplot(penguins, aes(x = species, y = body_mass_g, color = species)) + geom_point()
```

Vorhersage: Im ersten Plot sind alle Punkte rot, weil `color = "red"` außerhalb von `aes()` eine fixe Einstellung ist. Im zweiten Plot wird `species` auf die Farbe *gemappt* → jede Art bekommt eine eigene Farbe und es gibt eine Legende.

<br>R-Ergebnis (ausführen und vergleichen): Stimmt — Plot 1: alle Punkte rot, keine Legende. Plot 2: drei Farben (Adelie, Chinstrap, Gentoo) mit Legende rechts.

**b)** Was passiert, wenn du das `+` an den Zeilenanfang stellst?

```r
ggplot(penguins, aes(x = body_mass_g))
  + geom_histogram(binwidth = 250)
```

Vorhersage: Die erste Zeile ist schon ein vollständiger Befehl und wird allein ausgeführt (leeres Koordinatensystem). Die zweite Zeile beginnt mit `+` und wird als eigener Befehl gelesen → Fehler, kein Histogramm.

<br>R-Ergebnis: Es erscheint nur ein leerer Plot mit `body_mass_g` auf der x-Achse, danach ein Fehler: *„Cannot use `+` with a single argument. Did you accidentally put `+` on a new line?“*

---

## 4. Eine eigene Frage finden

Wähle zwei Zahlen-Spalten der Pinguine, die dich interessieren, und baue ein
Streudiagramm mit sinnvollen `labs()`-Achsentiteln. Ergänze `geom_smooth()`.

- Deine Frage (in einem Satz): Haben Pinguine mit längerem Schnabel auch einen tieferen (dickeren) Schnabel? (`bill_length_mm` vs. `bill_depth_mm`)
- Was zeigt der Plot? (2 Sätze): Über alle Pinguine zusammen zeigt `geom_smooth()` einen leicht *negativen* Zusammenhang (r ≈ −0,24) — längere Schnäbel wirken flacher.

  Färbt man aber nach Art, ist der Zusammenhang innerhalb jeder Art klar *positiv* (r ≈ 0,39 bis 0,65); der negative Gesamttrend entsteht nur, weil Gentoos lange, aber flache Schnäbel haben (Simpson-Paradoxon).

---

## 5. Kapitel-Check (Kap. 2 — Workflow: basics)

Antworte in eigenen Worten (1–2 Sätze je Frage):

- Warum steht das `+` in `ggplot2` **immer am Zeilenende** — was würde auch
  technisch passieren, wenn du es ans Zeilenanfang stellst? Wie meldet sich R?

  Steht das `+` am Zeilenende, weiß R, dass der Befehl noch nicht fertig ist, und liest die nächste Zeile dazu. Am Zeilenanfang ist die vorige Zeile schon ein vollständiger Befehl und wird allein ausgeführt; die Zeile mit `+` steht dann allein → R meldet *„Cannot use `+` with a single argument“*.

- Warum speichert man Werte mit `<-` in einem Skript, statt sie in der
  Konsole direkt auszurechnen?

  Im Skript ist alles gespeichert und jederzeit reproduzierbar — man kann es nochmal ausführen, korrigieren und weitergeben. Mit `<-` gibt man Zwischenergebnissen einen Namen und kann später damit weiterrechnen, statt alles neu tippen zu müssen.
