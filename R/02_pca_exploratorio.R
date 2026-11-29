# =============================================================================
# 02_pca_exploratorio.R
# Proyecto: Capacidad residual a flexión de vigas de concreto armado corroídas
# Propósito: PCA exploratorio (Sesión 3). Responde dos preguntas:
#   1. ¿Hay grupos de predictores redundantes que podrían resumirse?
#   2. ¿Los programas experimentales forman grupos propios? (respalda H2)
# Solo usa predictores; no mira la variable objetivo.
# Autor:     Edgar Grimaldo Matto Pablo
# Fecha:     2026-11-14
# =============================================================================

library(readr)
library(dplyr)
library(stringr)
library(tidyr)
library(ggplot2)

# -----------------------------------------------------------------------------
# 1. Lectura y muestra de análisis (criterios de la propuesta, apartado 4)
# -----------------------------------------------------------------------------
limpiar_nombres <- function(x) {
  x |>
    str_replace_all("η", "eta") |>
    str_replace_all("μ", "mu") |>
    str_replace_all("Δ", "delta") |>
    str_replace_all("ρ", "rho") |>
    iconv(to = "ASCII//TRANSLIT") |>
    str_to_lower() |>
    str_replace_all("[^a-z0-9]+", "_") |>
    str_replace_all("^_|_$", "")
}

vigas <- read_csv(file.path("data", "raw", "Database.csv"),
                  show_col_types = FALSE, name_repair = "unique_quiet")
names(vigas) <- limpiar_nombres(names(vigas))

muestra <- vigas |>
  filter(!is.na(no)) |>
  mutate(
    programa   = str_trim(str_extract(author_specimen_id, "^[^,]+")),
    falla      = str_trim(failure_mode),
    ensayo     = str_replace_all(str_trim(test_type_and_configuration), "-", "_")
  ) |>
  filter(
    str_detect(falla, "^Flexural-bending( \\((ductile|brittle)\\))?$"),  # falla por flexión
    !str_detect(ensayo, "CONT"),                                          # simplemente apoyada
    !is.na(mass_loss_tensile_bars_etam)                                   # pérdida de masa reportada
  )

cat("Muestra de análisis:", nrow(muestra), "vigas de",
    n_distinct(muestra$programa), "programas\n")

# -----------------------------------------------------------------------------
# 2. Grupos de predictores numéricos (nombres del diccionario de datos)
# -----------------------------------------------------------------------------
grupos <- list(
  geometria = c("width_mm", "depth_mm", "length_mm", "test_length_mm",
                "shear_span_x_mm", "side_cover_to_ctr_of_tension_bar_mm",
                "bottom_cover_to_ctr_of_tension_bar_mm",
                "top_cover_to_ctr_of_compression_bar_mm"),
  refuerzo  = c("tensile_bars", "diameter_tensile_bars_db_t_mm",
                "tension_reinforcement_ratio_pten", "compression_bars",
                "diameter_comp_bars_db_c_mm", "comp_reinforcement_ratio_pcom",
                "stirrup_legs", "stirrup_spacing_s_mm", "stirrup_diameter_ds_mm",
                "stirrup_volumetric_ratio_rhos"),
  materiales = c("f_c_mpa", "fy_longitudinal_bars_tensile_mpa",
                 "fsu_long_bars_mpa", "w_c_ratio"),
  corrosion = c("corrosion_zone_length_lc_mm",
                "corrosion_current_density_icorr_mua_cm2", "duration_days",
                "solution_concetration_nacl", "immersion_depth_mm",
                "mass_loss_tensile_bars_etam",
                "corrosion_penetration_depth_xaver_mm",
                "sustained_loading_ultimate")
)

# -----------------------------------------------------------------------------
# 3. Correlaciones fuertes dentro de cada grupo (|r| >= 0,7)
# -----------------------------------------------------------------------------
pares_fuertes <- function(datos, umbral = 0.7) {
  r <- cor(datos, use = "pairwise.complete.obs")
  r[lower.tri(r, diag = TRUE)] <- NA
  as.data.frame(as.table(r)) |>
    filter(!is.na(Freq), abs(Freq) >= umbral) |>
    transmute(variable_1 = Var1, variable_2 = Var2, r = round(Freq, 2)) |>
    arrange(desc(abs(r)))
}

for (g in names(grupos)) {
  cat("\n== Correlaciones |r| >= 0,7 en", g, "==\n")
  print(pares_fuertes(select(muestra, all_of(grupos[[g]]))), row.names = FALSE)
}

# -----------------------------------------------------------------------------
# 4. PCA por grupo (variables estandarizadas: media 0, desviación 1)
#    Se usan casos completos del grupo y se informa cuántos quedan.
# -----------------------------------------------------------------------------
pca_grupo <- function(datos) {
  completos <- tidyr::drop_na(datos)
  completos <- completos[, sapply(completos, sd) > 0, drop = FALSE]
  modelo <- prcomp(completos, center = TRUE, scale. = TRUE)
  list(modelo = modelo, n = nrow(completos))
}

resumen_varianza <- function(modelo) {
  v <- modelo$sdev^2
  tibble(componente = paste0("PC", seq_along(v)),
         autovalor  = round(v, 2),
         varianza_pct = round(100 * v / sum(v), 1),
         acumulada_pct = round(100 * cumsum(v) / sum(v), 1))
}

for (g in names(grupos)) {
  res <- pca_grupo(select(muestra, all_of(grupos[[g]])))
  cat("\n== PCA del grupo", g, "(n =", res$n, ") ==\n")
  print(head(resumen_varianza(res$modelo), 4))
  cat("Cargas de PC1 y PC2:\n")
  print(round(res$modelo$rotation[, 1:2], 2))
}

# -----------------------------------------------------------------------------
# 5. PCA global de todos los predictores numéricos
# -----------------------------------------------------------------------------
todas <- unlist(grupos, use.names = FALSE)
datos_global <- muestra |>
  select(programa, corrosion_method, all_of(todas)) |>
  drop_na()

pca_global <- prcomp(select(datos_global, all_of(todas)),
                     center = TRUE, scale. = TRUE)
var_global <- resumen_varianza(pca_global)

cat("\n== PCA global (n =", nrow(datos_global), "vigas,",
    n_distinct(datos_global$programa), "programas,", length(todas),
    "variables) ==\n")
print(head(var_global, 8))
cat("Componentes con autovalor > 1 (criterio de Kaiser):",
    sum(var_global$autovalor > 1), "\n")

# Scree plot
scree <- ggplot(head(var_global, 10),
                aes(x = factor(componente, levels = componente), y = varianza_pct)) +
  geom_col(fill = "#2E4A7A") +
  geom_line(aes(group = 1), colour = "grey30") +
  geom_point(colour = "grey30") +
  labs(x = NULL, y = "Varianza explicada (%)",
       title = "Scree plot del PCA global de predictores") +
  theme_minimal(base_size = 11)

# -----------------------------------------------------------------------------
# 6. ¿Cuánto de cada componente se explica por el programa experimental?
#    Eta cuadrado: proporción de la varianza del componente entre programas.
# -----------------------------------------------------------------------------
puntajes <- as_tibble(pca_global$x[, 1:3]) |>
  bind_cols(select(datos_global, programa, corrosion_method))

eta2 <- function(y, g) {
  media_g <- ave(y, g)
  sum((media_g - mean(y))^2) / sum((y - mean(y))^2)
}

efecto_programa <- tibble(
  componente = c("PC1", "PC2", "PC3"),
  eta2_programa = round(c(eta2(puntajes$PC1, puntajes$programa),
                          eta2(puntajes$PC2, puntajes$programa),
                          eta2(puntajes$PC3, puntajes$programa)), 3)
)
cat("\n== Proporción de cada componente explicada por el programa ==\n")
print(efecto_programa)

# Gráfico PC1-PC2: los 6 programas con más vigas en color, el resto en gris
top_prog <- names(sort(table(puntajes$programa), decreasing = TRUE))[1:6]
puntajes <- puntajes |>
  mutate(programa_graf = if_else(programa %in% top_prog, programa, "Otros programas"))

biplot_prog <- ggplot(puntajes, aes(PC1, PC2, colour = programa_graf)) +
  geom_point(alpha = 0.7, size = 1.8) +
  scale_colour_manual(values = c(setNames(
    c("#1b9e77", "#d95f02", "#7570b3", "#e7298a", "#66a61e", "#e6ab02"), top_prog),
    "Otros programas" = "grey75")) +
  labs(x = paste0("PC1 (", var_global$varianza_pct[1], " %)"),
       y = paste0("PC2 (", var_global$varianza_pct[2], " %)"),
       colour = "Programa",
       title = "Las vigas se agrupan por programa experimental") +
  theme_minimal(base_size = 11)

dir.create("figures", showWarnings = FALSE)
ggsave(file.path("figures", "02_scree_pca_global.png"), scree,
       width = 7, height = 4, dpi = 300, bg = "white")
ggsave(file.path("figures", "02_pca_global_por_programa.png"), biplot_prog,
       width = 8, height = 5, dpi = 300, bg = "white")
cat("\nFiguras guardadas en figures/\n")
