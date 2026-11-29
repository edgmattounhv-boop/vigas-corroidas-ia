# =============================================================================
# 05_diccionario_datos.R
# Propósito: generar el diccionario de datos del dataset curado combinando
#   - los metadatos escritos a mano (docs/metadatos_variables.csv), y
#   - las propiedades calculadas sobre los datos (tipo, faltantes, rango).
# Verifica que TODAS las variables del dataset curado estén documentadas.
# Salidas: docs/diccionario_datos.csv y docs/diccionario_datos.xlsx
# Autor:   Edgar Grimaldo Matto Pablo · Fecha: 2026-11-14
# =============================================================================

suppressPackageStartupMessages({ library(readr); library(dplyr); library(writexl) })

curado <- readRDS(file.path("data", "processed", "vigas_curadas.rds"))
meta   <- read_csv(file.path("docs", "metadatos_variables.csv"), show_col_types = FALSE)

# Cobertura completa en ambos sentidos
faltan_en_meta <- setdiff(names(curado), meta$variable)
sobran_en_meta <- setdiff(meta$variable, names(curado))
if (length(faltan_en_meta) > 0) stop("Sin documentar: ", paste(faltan_en_meta, collapse = ", "))
if (length(sobran_en_meta) > 0) stop("Documentadas pero ausentes: ", paste(sobran_en_meta, collapse = ", "))

describir <- function(x) {
  if (is.logical(x)) return(sprintf("TRUE: %d · FALSE: %d", sum(x, na.rm = TRUE), sum(!x, na.rm = TRUE)))
  if (is.numeric(x)) {
    if (all(is.na(x))) return("—")
    return(sprintf("%s a %s (mediana %s)",
                   format(signif(min(x, na.rm = TRUE), 4), decimal.mark = ","),
                   format(signif(max(x, na.rm = TRUE), 4), decimal.mark = ","),
                   format(signif(median(x, na.rm = TRUE), 4), decimal.mark = ",")))
  }
  niveles <- sort(table(x), decreasing = TRUE)
  if (length(niveles) > 6) return(sprintf("%d valores distintos", length(niveles)))
  paste(sprintf("%s (%d)", names(niveles), as.integer(niveles)), collapse = "; ")
}

propiedades <- tibble(
  variable      = names(curado),
  orden         = seq_along(curado),
  tipo_r        = vapply(curado, function(x) class(x)[1], character(1)),
  n_faltantes   = vapply(curado, function(x) sum(is.na(x)), integer(1)),
  pct_faltantes = round(100 * n_faltantes / nrow(curado), 1),
  valores_observados = vapply(curado, describir, character(1))
)

diccionario <- propiedades |>
  left_join(meta, by = "variable") |>
  transmute(orden, variable, descripcion, grupo, rol, tipo_r, unidad_escala,
            valores_validos, valores_observados, n_faltantes, pct_faltantes,
            fuente_origen, transformacion)

leeme <- tibble(
  columna = c("orden", "variable", "descripcion", "grupo", "rol", "tipo_r",
              "unidad_escala", "valores_validos", "valores_observados",
              "n_faltantes", "pct_faltantes", "fuente_origen", "transformacion"),
  significado = c(
    "Posición de la columna en data/processed/vigas_curadas.csv",
    "Nombre exacto de la columna (minúsculas, sin espacios ni tildes)",
    "Qué representa la variable",
    "Bloque temático: identificación, geometría, refuerzo, materiales, corrosión, variable derivada, respuesta, procedencia o calidad",
    "Uso previsto en el análisis: identificador, agrupación, predictor, respuesta, marca, control de calidad",
    "Tipo de dato en R (numeric, character, logical, integer)",
    "Unidad de medida o escala",
    "Dominio admisible según la física del problema o el manual de los autores",
    "Rango o categorías realmente presentes en el dataset curado (calculado)",
    "Número de valores faltantes en el dataset curado (calculado)",
    "Porcentaje de valores faltantes (calculado)",
    "Origen del dato: base original, tabla externa o variable derivada; incluye supuestos de los autores",
    "Transformación aplicada y decisión del registro que la justifica (Dxx)"),
  )
fuente <- tibble(
  dato = c("Dataset", "Base de origen", "Licencia", "Generado por", "Fecha", "Criterios de diseño del diccionario"),
  valor = c("data/processed/vigas_curadas.csv (697 vigas, 53 programas)",
            "Matthews, Palermo y Scott (2023), doi:10.5281/zenodo.8062007",
            "CC BY 4.0 (base original); se indican los cambios realizados",
            "R/04_preparacion_datos.R y R/05_diccionario_datos.R",
            as.character(Sys.Date()),
            "Una fila por variable, unidades explícitas, valores admisibles y procedencia (Broman y Woo, 2018; principio FAIR R1 de Wilkinson et al., 2016)"))

write_csv(diccionario, file.path("docs", "diccionario_datos.csv"), na = "")
write_xlsx(list(Diccionario = diccionario, Leeme = leeme, Fuente = fuente),
           file.path("docs", "diccionario_datos.xlsx"))
cat("Diccionario generado:", nrow(diccionario), "variables documentadas de",
    ncol(curado), "en el dataset curado\n")
