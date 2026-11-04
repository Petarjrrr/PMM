# Hausaufgabe UE 1 — Daten visualisieren (SA-01)
# Petar Jerinic

# install.packages(c("tidyverse", "palmerpenguins"))
library(tidyverse)
library(palmerpenguins)

# 1. Setup + erstes Ritual -------------------------------------------------
glimpse(penguins)

# 2. Einstiegsfrage nachbauen ----------------------------------------------
ggplot(penguins,
       aes(x = flipper_length_mm, y = body_mass_g, color = species)) +
  geom_point() +
  labs(x = "Flossengröße (mm)", y = "Körpermasse (g)")

# Kontrolle: mittlere Körpermasse je Art
penguins |>
  group_by(species) |>
  summarise(masse_mittel = mean(body_mass_g, na.rm = TRUE))

# 3a. Fixe Farbe vs. Farbe als Mapping -------------------------------------
ggplot(penguins, aes(x = species, y = body_mass_g)) + geom_point(color = "red")
ggplot(penguins, aes(x = species, y = body_mass_g, color = species)) + geom_point()

# 3b. "+" am Zeilenanfang (absichtlich falsch) ------------------------------
# ggplot(penguins, aes(x = body_mass_g))
#   + geom_histogram(binwidth = 250)
# richtig:
ggplot(penguins, aes(x = body_mass_g)) +
  geom_histogram(binwidth = 250)

# 4. Eigene Frage: Hängen Schnabellänge und Schnabeltiefe zusammen? ---------
ggplot(penguins, aes(x = bill_length_mm, y = bill_depth_mm)) +
  geom_point(aes(color = species)) +
  geom_smooth(method = "lm", color = "black") +                 # alle zusammen
  geom_smooth(aes(color = species), method = "lm", se = FALSE) + # je Art
  labs(x = "Schnabellänge (mm)", y = "Schnabeltiefe (mm)",
       color = "Art",
       title = "Schnabellänge vs. Schnabeltiefe")

# Korrelation gesamt vs. je Art
cor(penguins$bill_length_mm, penguins$bill_depth_mm, use = "complete.obs")
penguins |>
  group_by(species) |>
  summarise(r = cor(bill_length_mm, bill_depth_mm, use = "complete.obs"))
