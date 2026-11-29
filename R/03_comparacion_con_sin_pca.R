# =============================================================================
# 03_comparacion_con_sin_pca.R
# Proyecto: Capacidad residual a flexión de vigas de concreto armado corroídas
# Propósito: comparar dos caminos para modelar el momento experimental:
#   A) sin PCA: los 30 predictores numéricos originales;
#   B) con PCA: componentes principales calculados dentro de cada partición.
# Validación: SOLO por programa experimental (10 grupos de programas, 5
#   repeticiones). No se usa validación aleatoria para no anticipar la
#   prueba de la hipótesis H2, registrada el 2026-11-14.
# Autor:     Edgar Grimaldo Matto Pablo
# Fecha:     2026-11-14
# =============================================================================

library(readr)
library(dplyr)
library(stringr)
library(tidyr)
library(ranger)

set.seed(2026)

# -----------------------------------------------------------------------------
# 1. Muestra de análisis (mismos criterios que la propuesta y el script 02)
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
  mutate(programa = str_trim(str_extract(author_specimen_id, "^[^,]+")),
         falla    = str_trim(failure_mode),
         ensayo   = str_replace_all(str_trim(test_type_and_configuration), "-", "_")) |>
  filter(str_detect(falla, "^Flexural-bending( \\((ductile|brittle)\\))?$"),
         !str_detect(ensayo, "CONT"),
         !is.na(mass_loss_tensile_bars_etam))

predictores <- c(
  # geometría
  "width_mm", "depth_mm", "length_mm", "test_length_mm", "shear_span_x_mm",
  "side_cover_to_ctr_of_tension_bar_mm", "bottom_cover_to_ctr_of_tension_bar_mm",
  "top_cover_to_ctr_of_compression_bar_mm",
  # refuerzo
  "tensile_bars", "diameter_tensile_bars_db_t_mm", "tension_reinforcement_ratio_pten",
  "compression_bars", "diameter_comp_bars_db_c_mm", "comp_reinforcement_ratio_pcom",
  "stirrup_legs", "stirrup_spacing_s_mm", "stirrup_diameter_ds_mm",
  "stirrup_volumetric_ratio_rhos",
  # materiales
  "f_c_mpa", "fy_longitudinal_bars_tensile_mpa", "fsu_long_bars_mpa", "w_c_ratio",
  # corrosión
  "corrosion_zone_length_lc_mm", "corrosion_current_density_icorr_mua_cm2",
  "duration_days", "solution_concetration_nacl", "immersion_depth_mm",
  "mass_loss_tensile_bars_etam", "corrosion_penetration_depth_xaver_mm",
  "sustained_loading_ultimate")

X <- as.data.frame(muestra[, predictores])
y <- log(muestra$mmax_exp_knm)          # el momento varía de 0,2 a 162 kN·m
programa <- muestra$programa

cat("Vigas:", nrow(X), "| programas:", n_distinct(programa),
    "| predictores:", ncol(X), "| celdas faltantes:", sum(is.na(X)), "\n")

# -----------------------------------------------------------------------------
# 2. Preprocesamiento aprendido SOLO con la partición de entrenamiento
# -----------------------------------------------------------------------------
preparar <- function(X_ent, X_pru) {
  med <- sapply(X_ent, median, na.rm = TRUE)               # imputación por mediana
  for (j in names(X_ent)) {
    X_ent[[j]][is.na(X_ent[[j]])] <- med[[j]]
    X_pru[[j]][is.na(X_pru[[j]])] <- med[[j]]
  }
  mu <- sapply(X_ent, mean); de <- sapply(X_ent, sd)
  utiles <- names(de)[de > 0]
  Z_ent <- scale(X_ent[, utiles], center = mu[utiles], scale = de[utiles])
  Z_pru <- scale(X_pru[, utiles], center = mu[utiles], scale = de[utiles])
  list(Z_ent = as.data.frame(Z_ent), Z_pru = as.data.frame(Z_pru))
}

ajustar_y_predecir <- function(D_ent, y_ent, D_pru) {
  lin <- lm(y ~ ., data = cbind(D_ent, y = y_ent))
  bosque <- ranger(y ~ ., data = cbind(D_ent, y = y_ent),
                   num.trees = 500, seed = 2026)
  list(lineal = predict(lin, newdata = D_pru),
       bosque = predict(bosque, data = D_pru)$predictions)
}

# -----------------------------------------------------------------------------
# 3. Validación por programa: 10 grupos de programas x 5 repeticiones
# -----------------------------------------------------------------------------
progs <- unique(programa)
repeticiones <- 5
resultados <- list()
k_usados <- c()

for (r in seq_len(repeticiones)) {
  grupo_de_prog <- setNames(sample(rep(1:10, length.out = length(progs))), progs)
  pliegue <- grupo_de_prog[programa]
  pred <- matrix(NA, nrow(X), 6,
                 dimnames = list(NULL, c("sinPCA_lineal", "sinPCA_bosque",
                                         "PCA90_lineal", "PCA90_bosque",
                                         "PCA2_lineal", "PCA2_bosque")))
  for (f in 1:10) {
    ent <- pliegue != f; pru <- pliegue == f
    p <- preparar(X[ent, ], X[pru, ])

    # A) sin PCA
    a <- ajustar_y_predecir(p$Z_ent, y[ent], p$Z_pru)
    pred[pru, "sinPCA_lineal"] <- a$lineal
    pred[pru, "sinPCA_bosque"] <- a$bosque

    # B) con PCA (ajustado solo con entrenamiento)
    pc <- prcomp(p$Z_ent, center = FALSE, scale. = FALSE)
    acum <- cumsum(pc$sdev^2) / sum(pc$sdev^2)
    k90 <- which(acum >= 0.90)[1]
    k_usados <- c(k_usados, k90)
    S_ent <- as.data.frame(pc$x)
    S_pru <- as.data.frame(as.matrix(p$Z_pru) %*% pc$rotation)

    b <- ajustar_y_predecir(S_ent[, 1:k90, drop = FALSE], y[ent],
                            S_pru[, 1:k90, drop = FALSE])
    pred[pru, "PCA90_lineal"] <- b$lineal
    pred[pru, "PCA90_bosque"] <- b$bosque

    c2 <- ajustar_y_predecir(S_ent[, 1:2], y[ent], S_pru[, 1:2])
    pred[pru, "PCA2_lineal"] <- c2$lineal
    pred[pru, "PCA2_bosque"] <- c2$bosque
  }
  for (m in colnames(pred)) {
    e <- y - pred[, m]
    resultados[[length(resultados) + 1]] <- tibble(
      repeticion = r, modelo = m,
      rmse_log = sqrt(mean(e^2)),
      r2 = 1 - sum(e^2) / sum((y - mean(y))^2),
      error_mediano_pct = 100 * median(abs(exp(pred[, m]) - exp(y)) / exp(y)))
  }
}

tabla <- bind_rows(resultados) |>
  group_by(modelo) |>
  summarise(rmse_log = sprintf("%.3f ± %.3f", mean(rmse_log), sd(rmse_log)),
            R2 = sprintf("%.2f ± %.2f", mean(r2), sd(r2)),
            error_mediano_pct = sprintf("%.1f ± %.1f", mean(error_mediano_pct),
                                        sd(error_mediano_pct)),
            .groups = "drop") |>
  arrange(match(modelo, c("sinPCA_bosque", "sinPCA_lineal", "PCA90_bosque",
                          "PCA90_lineal", "PCA2_bosque", "PCA2_lineal")))

cat("\nComponentes necesarios para 90 % de varianza (por partición): ",
    min(k_usados), "a", max(k_usados), "\n")
cat("\n== Desempeño en programas no vistos (media ± desviación en 5 repeticiones) ==\n")
print(tabla, width = Inf)

# -----------------------------------------------------------------------------
# 4. Interpretabilidad: qué variables usa el bosque sin PCA (importancia por
#    permutación, modelo ajustado con toda la muestra; solo descriptivo)
# -----------------------------------------------------------------------------
p_all <- preparar(X, X)
bosque_all <- ranger(y ~ ., data = cbind(p_all$Z_ent, y = y), num.trees = 500,
                     importance = "permutation", seed = 2026)
imp <- sort(bosque_all$variable.importance, decreasing = TRUE)
cat("\n== Variables más importantes del bosque sin PCA ==\n")
print(round(head(imp, 8), 3))

write_csv(bind_rows(resultados), file.path("docs", "resultados_comparacion_pca.csv"))
cat("\nResultados por repetición guardados en docs/resultados_comparacion_pca.csv\n")
