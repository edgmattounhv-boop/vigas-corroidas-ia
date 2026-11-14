# =============================================================================
# 01_exploracion_inicial.R
# Proyecto: Capacidad residual a flexión de vigas de concreto armado corroídas
# Propósito: primera lectura de la base original y diagnóstico rápido.
#            No modifica la base original (data/raw); solo la lee y resume.
# Autor:     Edgar Grimaldo Matto Pablo
# Fecha:     2026-11-14
# =============================================================================

library(readr)
library(dplyr)
library(stringr)
library(ggplot2)

# -----------------------------------------------------------------------------
# 1. Lectura de la base original
#    El archivo es UTF-8 con BOM. Ojo: read_csv() recorta por defecto los
#    espacios sobrantes (trim_ws = TRUE), por lo que "Cylinder " y "Cylinder"
#    ya llegan unificados. Las columnas sin nombre se renombran sin aviso.
# -----------------------------------------------------------------------------
ruta_raw <- file.path("data", "raw", "Database.csv")
vigas_raw <- read_csv(ruta_raw, show_col_types = FALSE,
                      name_repair = "unique_quiet")

cat("Dimensiones del archivo original:", nrow(vigas_raw), "filas x",
    ncol(vigas_raw), "columnas\n")

# -----------------------------------------------------------------------------
# 2. Nombres de columna simples (sin espacios ni símbolos)
# -----------------------------------------------------------------------------
limpiar_nombres <- function(x) {
  x |>
    str_replace_all("η", "eta") |>   # letra griega eta
    str_replace_all("μ", "mu") |>    # letra griega mu
    str_replace_all("Δ", "delta") |> # letra griega delta mayúscula
    str_replace_all("ρ", "rho") |>   # letra griega rho
    iconv(to = "ASCII//TRANSLIT") |>
    str_to_lower() |>
    str_replace_all("[^a-z0-9]+", "_") |>
    str_replace_all("^_|_$", "")
}
names(vigas_raw) <- limpiar_nombres(names(vigas_raw))

# -----------------------------------------------------------------------------
# 3. Filas y columnas vacías arrastradas desde Excel
# -----------------------------------------------------------------------------
vigas <- vigas_raw |>
  filter(!is.na(no)) |>                        # filas sin número de registro
  select(where(~ !all(is.na(.x))))             # columnas completamente vacías

cat("Tras quitar filas y columnas vacías:", nrow(vigas), "vigas x",
    ncol(vigas), "variables\n")

# -----------------------------------------------------------------------------
# 4. Programa experimental de origen (texto antes de la primera coma)
# -----------------------------------------------------------------------------
vigas <- vigas |>
  mutate(programa = str_trim(str_extract(author_specimen_id, "^[^,]+")))

cat("Programas experimentales:", n_distinct(vigas$programa), "\n")

vigas |>
  count(programa, sort = TRUE, name = "n_vigas") |>
  print(n = 10)

# -----------------------------------------------------------------------------
# 5. Diagnóstico rápido de calidad
# -----------------------------------------------------------------------------
# 5a. Categorías escritas de más de una forma
cat("\nMétodo de ensayo de f'c tal como viene:\n")
print(table(vigas$comp_test_method, useNA = "ifany"))

cat("\nModo de falla tal como viene:\n")
print(table(vigas$failure_mode, useNA = "ifany"))

# 5b. Faltantes en las variables clave
vigas |>
  summarise(
    sin_perdida_masa = sum(is.na(mass_loss_tensile_bars_etam)),
    sin_momento_exp  = sum(is.na(mmax_exp_knm)),
    sin_maci         = sum(is.na(maci_knm))
  ) |>
  print()

# -----------------------------------------------------------------------------
# 6. Primera mirada al problema: momento experimental / momento ACI
# -----------------------------------------------------------------------------
vigas <- vigas |>
  mutate(razon_exp_aci = mmax_exp_knm / maci_knm)

cat("\nRelación Mexp/MACI en vigas de control (sin corrosión):\n")
vigas |>
  filter(str_trim(corrosion_method) == "C") |>
  summarise(
    n       = n(),
    mediana = median(razon_exp_aci),
    cv      = sd(razon_exp_aci) / mean(razon_exp_aci)
  ) |>
  print()

grafico <- ggplot(filter(vigas, !is.na(mass_loss_tensile_bars_etam)), aes(x = mass_loss_tensile_bars_etam, y = razon_exp_aci)) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "grey40") +
  geom_point(alpha = 0.4, colour = "#2E4A7A") +
  labs(
    x = "Pérdida de masa del acero de tracción (%)",
    y = "Momento experimental / momento ACI sin corrosión",
    title = "Primera mirada: ¿cuánto se aleja el ensayo del cálculo normativo?",
    caption = "Fuente: Matthews, Palermo y Scott (2023), doi:10.5281/zenodo.8062007"
  ) +
  theme_minimal(base_size = 11)

dir.create("figures", showWarnings = FALSE)
ggsave(file.path("figures", "01_razon_exp_aci_vs_perdida_masa.png"),
       grafico, width = 7, height = 4.5, dpi = 300, bg = "white")

cat("\nFigura guardada en figures/01_razon_exp_aci_vs_perdida_masa.png\n")
