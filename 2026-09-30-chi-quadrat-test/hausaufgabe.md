# Aufgabe KM7-02 — Der Chi-Quadrat-Test

Name: Petar Jerinic &nbsp;&nbsp;&nbsp; Abgabe: _____________

**Lektüre:** Navarro, [Statistik für Human- und Sozialwissenschaftler](https://learningstatisticswithr.com/book/)
(Pflicht) — **Kap. 12, Chi-Quadrat-Tests**. Aufgaben 4 und 6 beziehen sich
auf das Kapitel. Voraussetzung ist
[Lektion KM5-02](../../unterricht/KM5-02-binomialverteilung-und-annahmeschwelle/lesson.html)
(Binomialverteilung) — der Anpassungstest ist ihre Anwendung.

> **Setup-Ritual:** RStudio-Projekt `pmm-km7-02`, Skript `analyse.R`.
> **Daten:** `assets/betriebsdaten.csv` — Sollmaß 10,00 mm, Toleranz
> ± 0,15 mm. Gültige Messungen: 116 (vier fehlen und werden NA).

---

## 0. Der Datensatz

```r
library(tidyverse)
daten <- read_csv(".../assets/betriebsdaten.csv") |>
  mutate(iok = if_else(is.na(masse_mm), NA,
              if_else(abs(masse_mm - 10) > 0.15,
                      "ausserhalb", "in_Toleranz")))
tab <- table(daten$maschine, daten$iok)
tab
```

```
          ausserhalb  in_Toleranz
M1                0           37
M2                0           39
M3                6           34
Sum               6          110
```

---

## 1. Vorhersagen (ohne R — erst hinschreiben!)

**a)** Wie viele gültige Messungen hat die Tabelle insgesamt?
116 Warum nicht 120? Bei vier Teilen fehlt `masse_mm`. Sie werden zu `NA`, und `table()` lässt `NA` standardmäßig weg.

**b)** Wie viele Ausschusteile wären bei **Unabhängigkeit** (H0) in Zeile
M1 zu erwarten? Rechne die Formel von Hand:

$$\text{erwartet}_{ij} = \frac{\text{Zeilensumme}_i \cdot \text{Spaltensumme}_j}{\text{Gesamtsumme}}$$

Erwartet M1 außen: (37 · 6) / 116 = 222 / 116 ≈ 1,91

**c)** Wie viele der sechs Zellen liegen erwartungsgemäß unter 5? Die Regel
verlangt: mindestens 80 % müssen &ge; 5 sein. Ist sie hier erfüllt?
3 von 6 Zellen (die ganze Spalte „außerhalb“: 1,91 / 2,02 / 2,07). Nur 50 % sind ≥ 5, die Regel ist also nicht erfüllt. Welches Testverfahren folgt daraus? Der exakte Test nach Fisher (`fisher.test`) statt bzw. zusätzlich zum Chi-Quadrat-Test.

---

## 2. Die Teststatistik von Hand

**a)** Berechne den Beitrag jeder der drei Zellen in der Spalte
„außerhalb":

$$\frac{(\text{beobachtet} - \text{erwartet})^2}{\text{erwartet}}$$

| Zelle | beobachtet | erwartet | Beitrag |
|-------|-----------|----------|---------|
| M1 außerhalb | 0 | 37·6/116 = 1,914 | (0 − 1,914)² / 1,914 = 1,914 |
| M2 außerhalb | 0 | 39·6/116 = 2,017 | (0 − 2,017)² / 2,017 = 2,017 |
| M3 außerhalb | 6 | 40·6/116 = 2,069 | (6 − 2,069)² / 2,069 = 15,452 / 2,069 ≈ 7,47 |

**b)** Berechne dieselbe Tabelle mit R und vergleiche Zelle für Zelle.
Wo weicht deine Handrechnung am stärksten ab, und warum?

```r
erwartet <- outer(rowSums(tab), colSums(tab)) / sum(tab)
round((tab - erwartet)^2 / erwartet, 4)
```

```
     ausserhalb in_Toleranz
  M1     1.9138      0.1044
  M2     2.0172      0.1100
  M3     7.4690      0.4074
```

Am stärksten weicht die Zelle M3 außerhalb ab (z. B. 7,46 statt 7,469, wenn man den Erwartungswert auf 2,07 rundet). Dort steht ein kleiner Erwartungswert im Nenner, und die Abweichung von ≈ 3,93 wird quadriert. Ein Rundungsfehler im Erwartungswert wirkt sich deshalb doppelt aus, im Zähler (quadriert) und im Nenner. Bei M1 und M2 gilt (0 − e)²/e = e, dort pflanzt sich der Rundungsfehler nur einfach fort.

Summe der Beiträge: 12,022 &nbsp; `chisq.test(tab)$statistic`: 12,022

**c)** Welche Zelle trägt den größten Beitrag bei? Ist das die Zelle mit
der größten relativen Abweichung, oder die mit dem kleinsten Nenner?
Begründe. Den größten Beitrag liefert M3 außerhalb (7,47). Ihre relative Abweichung ist zwar groß ((6 − 2,07)/2,07 ≈ +190 %, bei M1/M2 jeweils −100 %), entscheidend ist aber der kleine Nenner: Dieselbe absolute Abweichung von 3,93 bringt in der Spalte „in Toleranz“ (Nenner 37,9) nur 0,41. Große Abweichung und kleiner Nenner wirken also zusammen, weshalb seltene Kategorien die Teststatistik dominieren.

---

## 3. Der Unabhängigkeitstest

```r
chisq.test(tab)
fisher.test(tab)
```

- X&sup2;: 12,022 &nbsp; df: 2
- p-Wert (Chi): 0,0025 (0,002452) &nbsp; p-Wert (Fisher): 0,0032 (0,003177)
- Warum weichen die beiden leicht ab? Der Chi-Quadrat-Test nähert die Verteilung der Teststatistik durch die stetige χ²-Verteilung an, und bei so kleinen Erwartungswerten ist diese Näherung ungenau. Fisher rechnet exakt über alle möglichen Tabellen mit denselben Randsummen und kommt ohne Näherung aus.

**a)** Wie berechnet man die df? Zeige die Formel und die Zahlen:

df = ( 3 − 1) · ( 2 − 1) = 2 &nbsp; (Zeilen − 1) · (Spalten − 1)

**b)** R gibt eine Warnung aus. Schreib sie wörtlich auf:

`Warnmeldung: In chisq.test(tab) : Chi-Quadrat-Approximation kann inkorrekt sein` (engl.: *Chi-squared approximation may be incorrect*)

**c)** Übersetze den Chi-p-Wert in einen deutschen Satz, in dem die Zahl
0,0025 vorkommt. Dann sag, was daraus folgt (H0 verwerfen oder
behalten). „Wenn die Ausschussquote in Wahrheit nicht von der Maschine abhinge, würde man eine so große oder noch größere Abweichung wie in unseren Daten nur mit einer Wahrscheinlichkeit von 0,0025 (0,25 %) beobachten.“ Da 0,0025 < 0,05 ist, wird H0 verworfen: Ausschuss und Maschine hängen zusammen. Der Fisher-Test (p = 0,0032) bestätigt das.

---

## 4. Der Anpassungstest

Der Kunde gibt eine Sollquote von **10 % Ausschuss** vor.

**a)** Rechne die Anpassungstests für alle drei Maschinen:

```r
quoten <- daten |> filter(!is.na(masse_mm)) |>
  group_by(maschine) |>
  summarise(n = n(), aus = sum(iok == "ausserhalb"),
            .groups = "drop") |>
  mutate(in_toleranz = n - aus)

# Anpassungstest je Maschine gegen 10 % Ausschuss
lapply(split(quoten, quoten$maschine), function(q) {
  suppressWarnings(
    chisq.test(c(q$in_toleranz, q$aus), p = c(0.9, 0.1)))
})
```

| Maschine | beobachtet | erwartet | X&sup2; | p-Wert |
|----------|-----------|----------|--------|--------|
| M1 | 37 / 0 | 33,3 / 3,7 * | 4,11 | 0,043 |
| M2 | 39 / 0 | 35,1 / 3,9 * | 4,33 | 0,037 |
| M3 | 34 / 6 | 36 / 4,0 | 1,11 | 0,292 |

\* *Auf der Angabe stand bei M1 und M2 „37 / 3,7“ bzw. „39 / 3,9“. Richtig sind 90 % von n, also 33,3 bzw. 35,1, denn die erwarteten Werte müssen zusammen n ergeben.*

> Warum `suppressWarnings()`? Der Test warnt auch hier vor der
> Näherung — in Aufgabe 5 siehst du, ob die Warnung berechtigt ist.

**b)** Welche Maschine fällt statistisch auf? In <strong>welche
Richtung</strong> weicht sie ab — und wie erkennst du das, wenn der Test
nur einen p-Wert liefert? Auffällig sind M1 und M2 (p < 0,05), M3 dagegen nicht (p = 0,29). M1 und M2 weichen nach unten ab: 0 % Ausschuss statt 10 %, sie sind also besser als die Sollquote. M3 hat 15 % (6/40), das ist bei n = 40 noch mit 10 % vereinbar. Die Richtung zeigt der p-Wert nicht, weil X² die Abweichungen quadriert und das Vorzeichen verliert. Man sieht sie nur im Vergleich von beobachtet und erwartet (`$observed` vs. `$expected` bzw. `$residuals`): 0 < 3,7 heißt „weniger Ausschuss als erwartet“.

**c)** Erkläre in 3 Sätzen, warum ein Anpassungstest gegen eine
Sollverteilung <em>kein</em> Gütetest für den Prozess ist.

Der Anpassungstest prüft nur, ob die beobachteten Häufigkeiten mit der Sollverteilung vereinbar sind, und zwar zweiseitig. Ein signifikantes Ergebnis kann deshalb auch heißen, dass der Prozess besser ist als vorgegeben (wie bei M1/M2), und ein nicht signifikantes Ergebnis beweist keine gute Qualität, sondern nur, dass die Daten nicht gegen 10 % sprechen. Außerdem sagt die Ausschussquote nichts über Lage und Streuung der Maße (Zentrierung, Cpk, Trends über Chargen) aus, dafür braucht man Prozessfähigkeitskennzahlen und Regelkarten.

**d)** M3 hat 6 von 40 Ausschusteilen, M1 und M2 keine. Welche Frage
beantwortet der Anpassungstest, und welche <em>nicht</em>?

Beantwortet: Ist die Ausschussquote einer einzelnen Maschine mit der Sollquote von 10 % vereinbar? (M1/M2: nein, M3: ja) Beantwortet nicht: Unterscheiden sich die Maschinen untereinander, ist M3 schlechter als M1/M2, ist eine Maschine schlechter als erlaubt (einseitig)? Auch die Ursache der Abweichung bleibt offen.

---

## 5. Voraussetzungen prüfen

**a)** Welche der sechs erwarteten Häufigkeiten liegen unter 5? Trage sie ein:

M1 außen 1,91 · M2 außen 2,02 · M3 außen 2,07 Wie viele Prozent der Zellen sind das? 3 von 6 = 50 %

**b)** Die 80-%-Regel verlangt also: erfüllt / nicht erfüllt
(nur 50 % der Zellen ≥ 5 statt 80 %). Was bedeutet das für die Verlässlichkeit von
`p = 0,0025`? Der Wert ist nur eine Näherung und nicht exakt verlässlich. Man sollte sich auf den exakten Fisher-Test stützen (p = 0,0032). Der führt zur selben Entscheidung (H0 verwerfen), das Ergebnis ist also robust, nur die genaue Zahl 0,0025 nicht.

**c)** R gibt <em>auch</em> beim Anpassungstest aus Aufgabe 4 eine
Warnung aus. Führe ihn ohne `suppressWarnings()` aus und notiere den Wortlaut.
Warum? Überlege, wie viele Fälle je Zelle erwartet werden — bei M1 sind
das 37 in Toleranz gegen 3,7 außerhalb. Was folgt daraus für die
Verlässlichkeit aller p-Werte in Aufgabe 4? Wortlaut (bei allen drei Maschinen): `Warnmeldung: In chisq.test(c(q$in_toleranz, q$aus), p = c(0.9, 0.1)) : Chi-Quadrat-Approximation kann inkorrekt sein`. Grund: Die erwartete Häufigkeit „außerhalb“ beträgt nur 3,7 / 3,9 / 4,0, also unter 5. Damit liegt bei jeder Maschine 1 von 2 Zellen (50 %) unter 5. Alle p-Werte aus Aufgabe 4 sind daher nur Näherungen. Kontrolle mit dem exakten Binomialtest `binom.test(aus, n, p = 0.1)`: M1 p = 0,048, M2 p = 0,030, M3 p = 0,287. Die Entscheidungen bleiben gleich, M1 liegt aber knapp an der 5-%-Grenze und ist vorsichtig zu interpretieren.

---

## 6. Kapitel-Check (Navarro Kap. 12)

**a)** Nenne die **drei** Voraussetzungen des Chi-Quadrat-Tests aus dem
Kapitel und prüfe, welche in diesem Datensatz erfüllt sind:

1. Häufigkeitsdaten kategorialer Variablen: Jede Beobachtung fällt in genau eine Zelle, getestet werden Anzahlen. → erfüllt (jedes Teil ist genau einmal „in Toleranz“ oder „außerhalb“, die NAs sind entfernt).
2. Unabhängigkeit der Beobachtungen: Jedes Teil wird nur einmal gezählt, es gibt keine Messwiederholungen. → im Wesentlichen erfüllt (verschiedene Teile). Einschränkung: Teile derselben Charge könnten zusammenhängen.
3. Erwartete Häufigkeiten ausreichend groß (≥ 5 in mindestens 80 % der Zellen). → nicht erfüllt (50 % < 5), daher Fisher-Test bzw. exakter Binomialtest.

**b)** Erkläre den Unterschied zwischen Unabhängigkeitstest und
Anpassungstest in eigenen Worten: Welche Frage stellt welcher, und wie
wird in R der Unterschied am Aufruf sichtbar? Der Unabhängigkeitstest fragt, ob zwei kategoriale Variablen zusammenhängen („Hängt der Ausschuss von der Maschine ab?“). Die Erwartungswerte kommen dabei aus den Randsummen der Daten. Der Anpassungstest fragt, ob eine Variable einer vorgegebenen Verteilung folgt („Passt die Ausschussquote zu 10 %?“). Die Erwartungswerte kommen hier von außen. In R: Unabhängigkeitstest = `chisq.test(tab)` mit einer Kreuztabelle und ohne `p`; Anpassungstest = `chisq.test(c(...), p = c(0.9, 0.1))` mit einem Vektor und einer vorgegebenen Verteilung `p`.

**c)** Ein Kollege sagt: „Der Chi-Test sagt, dass M3 schlecht ist, weil
0,0025 < 0,05." Hat er recht? Begründe in 2 Sätzen — denke an Richtung
und daran, was ein Anpassungstest gerade <em>nicht</em> kann.

Nein. Die 0,0025 stammt aus dem Unabhängigkeitstest und sagt nur, dass sich die Maschinen unterscheiden, aber weder welche Maschine noch in welche Richtung. Im Anpassungstest gegen 10 % ist M3 gar nicht auffällig (p = 0,29), auffällig sind M1 und M2, und zwar nach unten (besser). Ein zweiseitiger Test kann also ohnehin nicht zeigen, dass eine Maschine „schlecht“ ist.
