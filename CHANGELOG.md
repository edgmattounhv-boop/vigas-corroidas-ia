# Registro de cambios

Todos los cambios relevantes del proyecto se anotan aquí, del más reciente al más antiguo.

## [Sin versión] — 2026-12-09 · DOI de Zenodo

### Cambiado
- DOI asignado por Zenodo al publicar v4.0.0: 10.5281/zenodo.25020969 (versión) y 10.5281/zenodo.25020968 (todas las versiones). Se agregó a `README.md` (insignia), `CITATION.cff` y a la sección de disponibilidad del artículo (`docs/Articulo_final_Matto_et_al.docx` y `.pdf`).

## [4.0.0] — 2026-12-09 · Artículo final (etiqueta v4.0.0)

### Agregado
- `notebooks/S1112_analisis_exploratorios_articulo_final.ipynb`: prueba de variables sustitutas, auditoría de cobertura por subgrupos, calibración conformal por banda y triaje conformal, con sus salidas.
- `resultados/articulo/`: tablas de variables sustitutas, cobertura por banda y por método, triaje conformal, auditoría del clasificador y descriptiva de la base; `figures/articulo/fig_equidad_cobertura_por_banda.png`.
- `docs/Articulo_final_Matto_et_al.docx` y `.pdf`: artículo final con la sección de ética, regulación y equidad, y la ficha de equidad.
- `docs/referencias_verificadas.json`: 85 referencias (10 nuevas: equidad, predicción conformal y marco legal peruano).

### Cambiado
- `CITATION.cff` y `.zenodo.json`: versión 4.0.0, nombres con tildes (Pérez Muñoz, Málaga Yllpa).
- `docs/registro_decisiones.csv`: decisiones D33 a D35. `docs/hipotesis_registradas.md`: agregado con los análisis exploratorios.
- `README.md`: estado, autores y pasos de la versión 4.0.0.

## [3.0.0-avance] — 2026-12-05 · Avance del artículo (etiqueta v3.0.0-avance)

### Agregado
- `notebooks/S910_H1_H2_H3_avance_articulo.ipynb`: revisión de fy0, H1 (factor de corrección por programa), H2 en regresión y H3 (límites inferiores conformales), con sus salidas.
- `resultados/articulo/`: siete tablas; `figures/articulo/`: dos figuras.
- `LICENSE`, `CITATION.cff`, `.zenodo.json` y `requirements.txt` para publicar el repositorio y obtener el DOI.
- `docs/referencias_verificadas.json`: 75 referencias con DOI comprobado en Crossref.

### Cambiado
- fy0 corregida en 8 vigas de corrosión ambiental (D30); la variante B del momento cambia en esas vigas.
- `docs/registro_decisiones.csv`: decisiones D30 a D32. `docs/hipotesis_registradas.md`: agregado fechado con el resultado de H1, H2 y H3.
- `README.md`: autores, estado, licencia y pasos del avance.

## [2.0.0] — 2026-11-28 · Unidad II: comparación de modelos y red neuronal (etiqueta v2.0-unidad2)

### Agregado
- `R/06_datos_unidad2.R`: genera `data/processed/vigas_unidad2.csv` (697 vigas, respuesta `norma_sobrestima`, 53 predictores), `data/processed/grupos_programa_unidad2.csv` y `docs/variables_unidad2.csv`.
- `notebooks/S56_tarea1_B6_vigas.ipynb`: paso B6 del laboratorio B aplicado a las vigas (tarea 1), ejecutado.
- `notebooks/S56_red_con_mis_datos.ipynb`: cuaderno de la tarea 4 con mis datos (R1 a R4), ejecutado, con interpretaciones.
- `notebooks/S56_complementos_figuras.ipynb`: figuras, errores, coeficientes de Elastic Net y complemento de validación por programa (H2).
- `notebooks/S56_mini_RAG_vigas.ipynb`: mini-RAG opcional con mis fuentes verificadas (para ejecutar en Colab).
- `resultados/`: tablas de las tareas 1 y 4 y de los complementos.
- `figures/unidad2/`: siete figuras del documento.
- `docs/Unidad2_Matto_Edgar.docx` y `.pdf`: documento DESPUÉS de las sesiones 5 y 6 con las cuatro tareas.

### Cambiado
- `docs/registro_decisiones.csv`: decisiones D25 a D29.
- `docs/hipotesis_registradas.md`: agregado fechado con la pregunta de trabajo de la Unidad II (las hipótesis originales no se editaron).
- `referencias.bib`: Abushanab et al. (2023) y Fu et al. (2022).

## [1.0.0] — 2026-11-14 · Producto de la Unidad I (etiqueta v1.0-unidad1)

### Agregado
- `R/funciones.R`: funciones compartidas (nombres limpios, momento nominal por compatibilidad de deformaciones según ACI 318-19 / E.060, eta cuadrado).
- `R/04_preparacion_datos.R`: script de preparación de inicio a fin; genera `data/processed/vigas_curadas.csv` y `.rds` (697 vigas, 77 variables) y `resumen_preparacion.csv`.
- `R/05_diccionario_datos.R`: genera `docs/diccionario_datos.xlsx` y `.csv` (77 variables, con valores válidos, observados, faltantes, fuente y transformación) a partir de `docs/metadatos_variables.csv`.
- `data/external/programas_experimentales.csv`: referencias de los 54 programas experimentales (tomadas de Matthews et al., 2024) con 40 DOI confirmados.
- `reporte_unidad1.qmd` y su versión renderizada `reporte_unidad1.html`: protocolo de preparación de datos y EDA orientado a hipótesis.
- `apa.csl` para citas en formato APA.

### Cambiado
- `docs/registro_decisiones.csv`: ampliado a 24 decisiones, con alternativa descartada y efecto en el número de casos o variables.
- `docs/diccionario_datos.csv` ahora documenta el dataset curado; el diccionario de la base original pasa a `docs/diccionario_base_original.csv`.
- `referencias.bib`: nuevas referencias del producto.

## [0.2.0] — 2026-11-14 · Actividad antes de la Sesión 3 (PCA)

### Agregado
- Diccionario de datos preliminar (`docs/diccionario_datos.csv`): 61 variables con nombre limpio, nombre original, grupo, rol, unidad y origen (medido, estimado o asumido según el manual).
- `R/02_pca_exploratorio.R`: correlaciones y PCA por grupos de predictores y PCA global; scree plot y gráfico PC1–PC2 por programa.
- `R/03_comparacion_con_sin_pca.R`: comparación de modelos con y sin PCA en validación por programa (10 grupos, 5 repeticiones); resultados en `docs/resultados_comparacion_pca.csv`.
- Decisiones D06 y D07 en el registro de decisiones.

## [0.1.0] — 2026-11-14 · Propuesta inicial (Sesión 1)

### Agregado
- Proyecto de RStudio (`vigas-corroidas-ia.Rproj`) y estructura de carpetas.
- Base original de Matthews et al. (2023), descargada de Zenodo, en `data/raw/`, con su manual (`Database_Key.pdf`) y una ficha de procedencia (`LEEME.md`) que incluye las sumas de verificación MD5.
- Código de ejemplo `R/01_exploracion_inicial.R`: lectura de la base, limpieza de filas y columnas vacías, identificación de los 54 programas experimentales, diagnóstico rápido de calidad y primera figura.
- Documento inicial de Quarto (`propuesta.qmd`).
- Propuesta inicial en PDF (`docs/`).
- Hipótesis de trabajo registradas con fecha (`docs/hipotesis_registradas.md`).
- Registro de decisiones sobre los datos (`docs/registro_decisiones.csv`), decisiones D01 a D05.
- Referencias del proyecto en BibTeX (`referencias.bib`).
- `README.md` con instrucciones para abrir el proyecto y `.gitignore` que excluye credenciales y archivos temporales.
