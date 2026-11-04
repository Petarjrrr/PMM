# KM7-02 — Chi-Quadrat-Test — analyse.R
library(tidyverse)

daten <- read_csv("../../assets/betriebsdaten.csv") |>
  mutate(iok = if_else(is.na(masse_mm), NA,
              if_else(abs(masse_mm - 10) > 0.15,
                      "ausserhalb", "in_Toleranz")))

tab <- table(daten$maschine, daten$iok)
addmargins(tab)

# --- Aufgabe 2: erwartete Häufigkeiten und Beiträge -----------------------
erwartet <- outer(rowSums(tab), colSums(tab)) / sum(tab)
round(erwartet, 4)
beitraege <- (tab - erwartet)^2 / erwartet
round(beitraege, 4)
sum(beitraege)
chisq.test(tab)$statistic

# --- Aufgabe 3: Unabhängigkeitstest ---------------------------------------
chisq.test(tab)   # Warnung: Chi-Quadrat-Approximation kann inkorrekt sein
fisher.test(tab)  # exakter Test, keine Näherung

# --- Aufgabe 4: Anpassungstest gegen 10 % Ausschuss -----------------------
quoten <- daten |> filter(!is.na(masse_mm)) |>
  group_by(maschine) |>
  summarise(n = n(), aus = sum(iok == "ausserhalb"),
            .groups = "drop") |>
  mutate(in_toleranz = n - aus)

lapply(split(quoten, quoten$maschine), function(q) {
  suppressWarnings(
    chisq.test(c(q$in_toleranz, q$aus), p = c(0.9, 0.1)))
})

# --- Aufgabe 5c: dasselbe ohne suppressWarnings() -------------------------
lapply(split(quoten, quoten$maschine), function(q) {
  chisq.test(c(q$in_toleranz, q$aus), p = c(0.9, 0.1))
})

# Kontrolle mit dem exakten Binomialtest (keine Näherung nötig)
lapply(split(quoten, quoten$maschine), function(q) {
  binom.test(q$aus, q$n, p = 0.1)
})
