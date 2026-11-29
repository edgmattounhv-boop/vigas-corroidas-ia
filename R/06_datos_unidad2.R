# =============================================================================
# 06_datos_unidad2.R
# Prepara el archivo de modelado de la Unidad II (Sesiones 5 y 6, tareas 1 y 4)
#
# Entrada : data/processed/vigas_curadas.rds  (697 vigas, 77 variables; script 04)
# Salidas : data/processed/vigas_unidad2.csv  (archivo que se sube a Colab)
#           docs/variables_unidad2.csv        (qué columna entra y por qué)
#
# Respuesta: norma_sobrestima = "Si" cuando el momento medido en el ensayo es
#            menor que el momento nominal de la norma (E.060 / ACI 318) calculado
#            con el área corroída y la fluencia original del acero (variante B).
#            Es lo que hace el ingeniero en campo: descontar el acero perdido.
#
# Reglas (registro de decisiones D25 a D28):
#   - se excluyen identificadores, el momento medido, todas las relaciones
#     Mexp/Mn y cualquier variable calculada con ellas (fuga de información);
#   - no se imputa ni se escala: lo hacen los cuadernos dentro del entrenamiento;
#   - la respuesta se escribe "Si"/"No" sin tilde para evitar errores de escritura
#     en la celda de configuración de Colab.
# =============================================================================

library(dplyr)
library(readr)

vigas <- readRDS("data/processed/vigas_curadas.rds")
stopifnot(nrow(vigas) == 697)

# --- 1. Respuesta binaria ----------------------------------------------------
vigas <- vigas |>
  mutate(norma_sobrestima = if_else(razon_exp_norma_as < 1, "Si", "No"))

# --- 2. Variables que entran al modelo ---------------------------------------
# Todas se conocen ANTES del ensayo: geometría, armado, materiales, condiciones
# de corrosión y el momento que entrega la norma.
predictores <- c(
  # ensayo y geometría
  "cross_section", "test_type_and_configuration", "sustained_loading_ultimate",
  "width_mm", "depth_mm", "length_mm", "test_length_mm", "shear_span_x_mm",
  "side_cover_to_ctr_of_tension_bar_mm", "bottom_cover_to_ctr_of_tension_bar_mm",
  "top_cover_to_ctr_of_compression_bar_mm",
  # armado longitudinal y transversal
  "reinforcement_design", "tensile_bars", "diameter_tensile_bars_db_t_mm",
  "tension_reinforcement_ratio_pten", "compression_bars",
  "diameter_comp_bars_db_c_mm", "comp_reinforcement_ratio_pcom",
  "longitudinal_bar_type", "tension_bar_end_anchorage", "lsplice_mm",
  "stirrup_legs", "stirrup_bar_type", "stirrup_spacing_s_mm",
  "stirrup_diameter_ds_mm", "stirrup_volumetric_ratio_rhos",
  # materiales
  "cement_type", "w_c_ratio", "comp_test_method", "fc_cil_mpa",
  "fy_longitudinal_bars_tensile_mpa", "fy0_mpa", "fsu_long_bars_mpa",
  # corrosión
  "corrosion_method", "cathode_type", "corrosion_zone_length_lc_mm",
  "corrosion_current_density_icorr_mua_cm2", "duration_days",
  "solution_concetration_nacl", "immersion_depth_mm",
  "wet_dry_cyclic_ratio_days", "mass_loss_tensile_bars_etam",
  # variables derivadas con sentido físico (D18)
  "d_mm", "as0_mm2", "asc_mm2", "asp_mm2", "a_d", "rho_c", "omega_c",
  # momentos teóricos, calculados sin usar el ensayo (D19, D22)
  "mn_verificacion_knm", "mn_norma_knm", "mn_norma_as_knm", "maci_knm"
)

excluidas <- tribble(
  ~variable, ~motivo,
  "programa_id, programa, doi_programa, author_specimen_id, grupo_replica",
    "Identificadores: no describen la viga y permitirían reconocer el programa",
  "mmax_exp_knm, log_mmax_exp",
    "Es el resultado del ensayo: con él la respuesta se calcula directamente",
  "razon_exp_norma, razon_exp_norma_as, razon_exp_aci",
    "Contienen la respuesta (fuga de información)",
  "flag_atipico",
    "Se calculó con la regla de Tukey sobre log(Mexp/Mn): fuga encubierta",
  "f_c_mpa",
    "Redundante con fc_cil_mpa (misma resistencia antes de convertir cubo a cilindro)",
  "flag_eta_faraday y las otras 7 marcas de procedencia",
    "Describen cómo se reportó el dato, no la viga; se reservan para análisis de sensibilidad",
  "n_replicas, flag_fila_repetida",
    "Describen la estructura de la base, no la viga"
)

unidad2 <- vigas |>
  select(id, norma_sobrestima, all_of(predictores)) |>
  # LightGBM no acepta nombres de columna con caracteres JSON ( : , " [ ] { } ).
  # Las columnas 0/1 que crea pd.get_dummies heredan el texto de la categoría,
  # así que «7:7» (ciclos húmedo:seco) se escribe «7_7». No cambia la información.
  mutate(across(where(is.character) & !all_of("norma_sobrestima"),
                ~ gsub('[][{}":,]', "_", .x)))

# --- 3. Verificaciones ------------------------------------------------------
prohibidas <- c("mmax_exp_knm", "log_mmax_exp", "razon_exp_norma",
                "razon_exp_norma_as", "razon_exp_aci", "flag_atipico",
                "programa", "programa_id", "author_specimen_id", "doi_programa")
stopifnot(
  nrow(unidad2) == 697,
  !any(prohibidas %in% names(unidad2)),
  !anyNA(unidad2$norma_sobrestima),
  !anyDuplicated(unidad2$id)
)

tabla_resp <- count(unidad2, norma_sobrestima) |> mutate(pct = round(100 * n / sum(n), 1))
print(tabla_resp)
cat("Casos:", nrow(unidad2), "| columnas:", ncol(unidad2),
    "| predictores:", length(predictores), "\n")

faltantes <- sapply(unidad2, function(x) sum(is.na(x)))
cat("Variables con faltantes (se rellenan con la mediana dentro del entrenamiento):\n")
print(sort(faltantes[faltantes > 0], decreasing = TRUE))

# --- 4. Guardar -------------------------------------------------------------
write_csv(unidad2, "data/processed/vigas_unidad2.csv", na = "")

# Archivo aparte con el programa de cada viga. NO entra a los modelos: solo se
# usa en el cuaderno de complementos para comparar la validación al azar con la
# validación que deja fuera programas completos (hipótesis H2).
write_csv(select(vigas, id, programa_id), "data/processed/grupos_programa_unidad2.csv")

doc_vars <- bind_rows(
  tibble(variable = "id", rol = "Identificador (EXCLUIR en Colab)",
         motivo = "Número de registro de la base original; no es predictor"),
  tibble(variable = "norma_sobrestima", rol = "Respuesta",
         motivo = "Si = Mexp / Mn(variante B) < 1; No = en caso contrario"),
  tibble(variable = predictores, rol = "Predictor",
         motivo = "Conocida antes del ensayo"),
  excluidas |> mutate(rol = "Excluida del archivo")
)
write_csv(doc_vars, "docs/variables_unidad2.csv")
cat("Listo: data/processed/vigas_unidad2.csv y docs/variables_unidad2.csv\n")
