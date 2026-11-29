# =============================================================================
# 04_preparacion_datos.R
# Proyecto: Capacidad residual a flexión de vigas de concreto armado corroídas
# Propósito: transformar la base original (data/raw) en el dataset curado
#            (data/processed), de inicio a fin y sin pasos manuales.
#            Cada bloque indica la decisión del registro que aplica (Dxx).
# Entradas:  data/raw/Database.csv
#            data/external/programas_experimentales.csv
# Salidas:   data/processed/vigas_curadas.csv y .rds
#            data/processed/resumen_preparacion.csv
# Autor:     Edgar Grimaldo Matto Pablo
# Fecha:     2026-11-14
# Nota:      no se imputa ni se escala aquí. Esas transformaciones se ajustan
#            con los datos y se harán dentro de la validación (Unidad II).
# =============================================================================

suppressPackageStartupMessages({
  library(readr); library(dplyr); library(stringr); library(tidyr)
})
source(file.path("R", "funciones.R"))

conteo <- list()   # registro del número de casos en cada paso
anotar <- function(datos, paso) {
  conteo[[length(conteo) + 1]] <<- tibble(paso = paso, vigas = nrow(datos),
                                          variables = ncol(datos))
  invisible(datos)
}

# -----------------------------------------------------------------------------
# 1. Lectura de la base original (D01, D03)
# -----------------------------------------------------------------------------
crudo <- read_csv(file.path("data", "raw", "Database.csv"),
                  col_types = cols(.default = col_character()),
                  na = character(), trim_ws = FALSE,
                  name_repair = "unique_quiet")
names(crudo) <- limpiar_nombres(names(crudo))
anotar(crudo, "Archivo original")

# -----------------------------------------------------------------------------
# 2. Filas y columnas vacías heredadas de Excel (D04)
# -----------------------------------------------------------------------------
vigas <- crudo |>
  filter(str_trim(no) != "") |>
  select(where(~ any(str_trim(.x) != "")))
anotar(vigas, "Sin filas ni columnas vacías")

# -----------------------------------------------------------------------------
# 3. Armonización de texto (D08) y valores que representan ausencia (D09)
# -----------------------------------------------------------------------------
vigas <- vigas |>
  mutate(across(everything(), str_trim)) |>
  mutate(across(everything(), ~ na_if(.x, ""))) |>
  mutate(
    comp_test_method = recode(comp_test_method, "Cubic" = "Cube"),
    test_type_and_configuration = str_replace_all(test_type_and_configuration, "-", "_"),
    tension_bar_end_anchorage = str_replace_all(tension_bar_end_anchorage, "_", "-"),
    cement_type = str_replace_all(cement_type, "-", "_"),
    failure_mode = case_when(
      failure_mode %in% c("Flexure-shear", "Flexural-shear") ~ "Flexural-shear",
      TRUE ~ failure_mode),
    # "N/A" en la base significa "no aplica" (manual de los autores)
    wet_dry_cyclic_ratio_days = na_if(wet_dry_cyclic_ratio_days, "N/A"),
    stirrup_bar_type = na_if(stirrup_bar_type, "N/A"),
    cathode_type = na_if(na_if(cathode_type, "N/A"), "Control"),
    # error de Excel en la ductilidad
    displacement_ductility_mudelta = na_if(displacement_ductility_mudelta, "#DIV/0!")
  )

# Tipos numéricos
numericas <- c(
  "no", "sustained_loading_ultimate", "width_mm", "depth_mm", "length_mm",
  "test_length_mm", "side_cover_to_ctr_of_tension_bar_mm",
  "bottom_cover_to_ctr_of_tension_bar_mm", "top_cover_to_ctr_of_compression_bar_mm",
  "tensile_bars", "diameter_tensile_bars_db_t_mm", "tension_reinforcement_ratio_pten",
  "compression_bars", "diameter_comp_bars_db_c_mm", "lsplice_mm",
  "fy_longitudinal_bars_tensile_mpa", "fsu_long_bars_mpa",
  "comp_reinforcement_ratio_pcom", "stirrup_legs", "stirrup_spacing_s_mm",
  "stirrup_diameter_ds_mm", "fy_s_stirrup_bars", "stirrup_volumetric_ratio_rhos",
  "w_c_ratio", "max_aggregate_size_mm", "f_c_mpa", "corrosion_zone_length_lc_mm",
  "corrosion_current_density_icorr_mua_cm2", "duration_days",
  "solution_concetration_nacl", "immersion_depth_mm", "mass_loss_tensile_bars_etam",
  "average_sample_length_mm", "corrosion_penetration_depth_xaver_mm",
  "shear_span_x_mm", "py_kn", "pmax_kn", "mmax_exp_knm", "residual_capacity_r",
  "maci_knm", "mmax_exp_maci", "deltay_mm", "deltault_mm",
  "elastic_stiffness_k_kn_mm", "displacement_ductility_mudelta")
vigas <- vigas |> mutate(across(all_of(numericas), as.numeric))

# -----------------------------------------------------------------------------
# 4. Programa experimental (D05) y corrección de un error tipográfico (D10)
# -----------------------------------------------------------------------------
vigas <- vigas |>
  mutate(programa = str_trim(str_extract(author_specimen_id, "^[^,]+")),
         programa = recode(programa, "Hu et al. 2019)" = "Hu et al. (2019)"))

# -----------------------------------------------------------------------------
# 5. Marcas de procedencia a partir de las notas de texto libre (D11)
#    Convierte supuestos y estimaciones de los autores en columnas legibles
#    por máquina (acción FAIR R1.2 de la propuesta).
# -----------------------------------------------------------------------------
nota <- function(patron) str_detect(coalesce(vigas$extra_notes, ""),
                                    regex(patron, ignore_case = TRUE))
vigas <- vigas |>
  mutate(
    flag_eta_faraday         = nota("Corrosion damage based on Faraday"),
    flag_fc_objetivo         = nota("based on target|target cube strength"),
    flag_fc_promediada       = nota("compressive strengths? averaged|average (28-day|cylindrical)|Only average"),
    flag_duracion_estimada   = nota("duration back calculated"),
    flag_icorr_no_reportada  = nota("current density and duration not reported"),
    flag_longitud_asumida    = nota("sample length assumed|Assumed both full length"),
    flag_solucion_asumida    = nota("Solution concentration assumed"),
    flag_cloruro_en_mezcla   = nota("cast in mix")
  )

# -----------------------------------------------------------------------------
# 6. Duplicados (D12): se revisan al final (paso 13), sobre el dataset curado,
#    distinguiendo réplicas de ensayo de filas con valores repetidos.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# 7. Criterios de inclusión (D13, D14, D15)
# -----------------------------------------------------------------------------
vigas <- vigas |>
  filter(str_detect(failure_mode, "^Flexural-bending( \\((ductile|brittle)\\))?$")) |>  # D13: flexión pura
  anotar("Falla por flexión") |>
  filter(!str_detect(test_type_and_configuration, "CONT")) |> # D14: simplemente apoyada
  anotar("Simplemente apoyada") |>
  filter(!is.na(mass_loss_tensile_bars_etam)) |>             # D15: pérdida de masa reportada
  anotar("Con pérdida de masa")

# -----------------------------------------------------------------------------
# 8. Unión con la tabla de programas experimentales (D16)
#    Relación muchos a uno: cada viga pertenece a un solo programa.
# -----------------------------------------------------------------------------
programas <- read_csv(file.path("data", "external", "programas_experimentales.csv"),
                      show_col_types = FALSE)
stopifnot(!any(duplicated(programas$programa)))              # la tabla no repite programas
sin_programa <- anti_join(vigas, programas, by = "programa")
stopifnot(nrow(sin_programa) == 0)                           # toda viga encuentra su programa
vigas <- left_join(vigas, select(programas, programa_id, programa, doi_programa = doi),
                   by = "programa", relationship = "many-to-one")
anotar(vigas, "Unida a la tabla de programas")

# -----------------------------------------------------------------------------
# 9. Resistencia del concreto en probeta cilíndrica (D17)
#    Eurocódigo 2 (EN 1992-1-1, tabla 3.1): la resistencia en cilindro es en
#    promedio 0,8 veces la resistencia en cubo para concretos de 20 a 50 MPa.
# -----------------------------------------------------------------------------
FACTOR_CUBO_CILINDRO <- 0.80
vigas <- vigas |>
  mutate(fc_cil_mpa = if_else(comp_test_method == "Cube",
                              FACTOR_CUBO_CILINDRO * f_c_mpa, f_c_mpa),
         flag_fc_convertida = comp_test_method == "Cube")

# -----------------------------------------------------------------------------
# 10. Variables derivadas con sentido estructural (D18)
# -----------------------------------------------------------------------------
vigas <- vigas |>
  mutate(
    d_mm        = depth_mm - bottom_cover_to_ctr_of_tension_bar_mm,     # peralte efectivo
    as0_mm2     = tensile_bars * pi * diameter_tensile_bars_db_t_mm^2 / 4, # acero inicial
    asc_mm2     = as0_mm2 * (1 - mass_loss_tensile_bars_etam / 100),      # acero corroído
    asp_mm2     = coalesce(compression_bars, 0) * pi *
                  coalesce(diameter_comp_bars_db_c_mm, 0)^2 / 4,           # acero en compresión
    a_d         = shear_span_x_mm / d_mm,                                  # esbeltez de corte
    rho_c       = asc_mm2 / (width_mm * d_mm),                             # cuantía corroída
    omega_c     = rho_c * fy_longitudinal_bars_tensile_mpa / fc_cil_mpa,   # índice mecánico
    log_mmax_exp = log(mmax_exp_knm)
  )

# -----------------------------------------------------------------------------
# 11. Momento según el método de flexión de la E.060 y el ACI 318 (D19)
#     a) Verificación: con los datos originales sin corrosión, comparado con
#        MACI de los autores en las vigas de control.
#     b) Momento normativo con área y fluencia reducidas por corrosión, y
#        f'c en cilindro: base del factor de corrección (H1).
# -----------------------------------------------------------------------------
#     c) Variante B (D22): área corroída con la fluencia original del acero,
#        que es la práctica habitual (solo se descuenta el área perdida).
#        La fluencia original se reconstruye invirtiendo el modelo empírico
#        de los autores (Database Key, tabla 1): fy,c = k(ηm)·fy0.
vigas <- vigas |>
  mutate(
    k_fy = case_when(
      corrosion_method == "C" ~ 1,
      mass_loss_tensile_bars_etam >= 27.5 ~ 0.82 - 0.0086 * mass_loss_tensile_bars_etam,
      corrosion_method %in% c("N", "EI") ~ 1 - 0.0101 * mass_loss_tensile_bars_etam,
      TRUE ~ 1 - 0.0183 * mass_loss_tensile_bars_etam),
    fy0_mpa = fy_longitudinal_bars_tensile_mpa / k_fy
  )

vigas <- vigas |>
  rowwise() |>
  mutate(
    mn_verificacion_knm = mn_compatibilidad(
      width_mm, d_mm, top_cover_to_ctr_of_compression_bar_mm, as0_mm2, asp_mm2,
      fy_longitudinal_bars_tensile_mpa, fy_longitudinal_bars_tensile_mpa, f_c_mpa),
    mn_norma_knm = mn_compatibilidad(            # variante A: área y fluencia reducidas
      width_mm, d_mm, top_cover_to_ctr_of_compression_bar_mm, asc_mm2, asp_mm2,
      fy_longitudinal_bars_tensile_mpa, fy_longitudinal_bars_tensile_mpa, fc_cil_mpa),
    mn_norma_as_knm = mn_compatibilidad(         # variante B: solo área reducida
      width_mm, d_mm, top_cover_to_ctr_of_compression_bar_mm, asc_mm2, asp_mm2,
      fy0_mpa, fy0_mpa, fc_cil_mpa)
  ) |>
  ungroup() |>
  mutate(razon_exp_norma    = mmax_exp_knm / mn_norma_knm,
         razon_exp_norma_as = mmax_exp_knm / mn_norma_as_knm,
         razon_exp_aci      = mmax_exp_knm / maci_knm)

control <- filter(vigas, corrosion_method == "C")
dif <- control$mn_verificacion_knm / control$maci_knm - 1
cat(sprintf("Verificación contra MACI (%d vigas de control): %.0f %% dentro de ±2 %%\n",
            nrow(control), 100 * mean(abs(dif) <= 0.02, na.rm = TRUE)))

# -----------------------------------------------------------------------------
# 12. Atípicos (D20): se marcan, no se eliminan. Regla de Tukey sobre el
#     logaritmo de la relación momento experimental / momento normativo
#     (fuera de Q1 - 1,5·RIC o Q3 + 1,5·RIC), o pérdida de masa > 50 %.
#     La relación es asimétrica; el logaritmo la vuelve casi simétrica.
# -----------------------------------------------------------------------------
lr <- log(vigas$razon_exp_norma)
q <- quantile(lr, c(0.25, 0.75), na.rm = TRUE); ric <- diff(q)
limites_razon <- exp(c(q[1] - 1.5 * ric, q[2] + 1.5 * ric))
cat(sprintf("Límites de la relación para marcar atípicos: %.2f a %.2f\n",
            limites_razon[1], limites_razon[2]))
vigas <- vigas |>
  mutate(flag_atipico = razon_exp_norma < limites_razon[1] |
                        razon_exp_norma > limites_razon[2] |
                        mass_loss_tensile_bars_etam > 50)

# -----------------------------------------------------------------------------
# 13. Selección de columnas del dataset curado (D07, D21)
# -----------------------------------------------------------------------------
curado <- vigas |>
  transmute(
    id = no, programa_id, programa, doi_programa, author_specimen_id,
    # ensayo y geometría
    cross_section, test_type_and_configuration, sustained_loading_ultimate,
    width_mm, depth_mm, length_mm, test_length_mm, shear_span_x_mm,
    side_cover_to_ctr_of_tension_bar_mm, bottom_cover_to_ctr_of_tension_bar_mm,
    top_cover_to_ctr_of_compression_bar_mm,
    # refuerzo
    reinforcement_design, tensile_bars, diameter_tensile_bars_db_t_mm,
    tension_reinforcement_ratio_pten, compression_bars, diameter_comp_bars_db_c_mm,
    comp_reinforcement_ratio_pcom, longitudinal_bar_type, tension_bar_end_anchorage,
    lsplice_mm, stirrup_legs, stirrup_bar_type, stirrup_spacing_s_mm,
    stirrup_diameter_ds_mm, stirrup_volumetric_ratio_rhos,
    # materiales
    cement_type, w_c_ratio, comp_test_method, f_c_mpa, fc_cil_mpa,
    fy_longitudinal_bars_tensile_mpa, fy0_mpa, fsu_long_bars_mpa,
    # corrosión
    corrosion_method, cathode_type, corrosion_zone_length_lc_mm,
    corrosion_current_density_icorr_mua_cm2, duration_days,
    solution_concetration_nacl, immersion_depth_mm, wet_dry_cyclic_ratio_days,
    mass_loss_tensile_bars_etam,
    # variables derivadas
    d_mm, as0_mm2, asc_mm2, asp_mm2, a_d, rho_c, omega_c,
    mn_verificacion_knm, mn_norma_knm, mn_norma_as_knm,
    # respuestas
    mmax_exp_knm, log_mmax_exp, maci_knm, razon_exp_aci, razon_exp_norma,
    razon_exp_norma_as,
    # marcas de procedencia y calidad
    flag_eta_faraday, flag_fc_objetivo, flag_fc_promediada, flag_fc_convertida,
    flag_duracion_estimada, flag_icorr_no_reportada, flag_longitud_asumida,
    flag_solucion_asumida, flag_cloruro_en_mezcla, flag_atipico
  )
# Duplicados (D12). Dos situaciones distintas:
#  - grupo_replica: vigas con las mismas entradas (réplicas de un mismo ensayo).
#    Son especímenes físicos distintos y se conservan.
#  - flag_fila_repetida: vigas idénticas también en el momento medido; indica
#    que el programa reportó valores promedio por condición de ensayo.
entradas <- setdiff(names(curado),
                    c("id", "author_specimen_id", "mmax_exp_knm", "log_mmax_exp",
                      "razon_exp_aci", "razon_exp_norma", "razon_exp_norma_as",
                      "flag_atipico"))
curado <- curado |>
  group_by(across(all_of(entradas))) |>
  mutate(grupo_replica = cur_group_id(), n_replicas = n()) |>
  ungroup() |>
  mutate(flag_fila_repetida =
           duplicated(select(curado, -id, -author_specimen_id)) |
           duplicated(select(curado, -id, -author_specimen_id), fromLast = TRUE))
cat("Vigas en grupos de réplicas:", sum(curado$n_replicas > 1),
    "| vigas con valores repetidos (incluida la respuesta):",
    sum(curado$flag_fila_repetida), "\n")
anotar(curado, "Dataset curado")

# -----------------------------------------------------------------------------
# 14. Controles de calidad finales y guardado
# -----------------------------------------------------------------------------
stopifnot(
  nrow(curado) == 697,
  !any(duplicated(curado$id)),
  all(curado$mass_loss_tensile_bars_etam >= 0 & curado$mass_loss_tensile_bars_etam < 100),
  all(curado$d_mm > 0), all(!is.na(curado$mn_norma_knm)),
  all(!is.na(curado$mn_norma_as_knm))
)

dir.create(file.path("data", "processed"), showWarnings = FALSE)
write_csv(curado, file.path("data", "processed", "vigas_curadas.csv"), na = "")
saveRDS(curado, file.path("data", "processed", "vigas_curadas.rds"))
write_csv(bind_rows(conteo), file.path("data", "processed", "resumen_preparacion.csv"))

cat("\nDataset curado:", nrow(curado), "vigas,", ncol(curado), "variables,",
    n_distinct(curado$programa), "programas\n")
print(bind_rows(conteo))
