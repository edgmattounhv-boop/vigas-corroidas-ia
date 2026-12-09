# Capacidad residual a flexión de vigas de concreto armado corroídas

[![DOI](https://zenodo.org/badge/github/1457514592.svg)](https://doi.org/10.5281/zenodo.25020968)

**Título provisional:** Evaluación de la capacidad residual a flexión de vigas de concreto armado corroídas con aprendizaje automático: límites inferiores confiables y validación por programa experimental para la toma de decisiones en campo.

**Curso:** Ciencia de datos e IA aplicada · Escuela de Posgrado, Universidad Peruana Unión
**Autores:** Edgar Grimaldo Matto Pablo (autor principal), Heinz Felipa Alejos, Greysi Pérez Muñoz, Yaser Málaga Yllpa y Jeferson Carranza
**Estado:** artículo final (versión v4.0.0): H1, H2 y H3, análisis exploratorios de equidad y triaje conformal, y el artículo en `docs/Articulo_final_Matto_et_al.docx` y `.pdf`
**Licencia:** código MIT; datos CC BY 4.0 (ver `LICENSE`). **DOI (Zenodo):** versión v4.0.0 https://doi.org/10.5281/zenodo.25020969; todas las versiones https://doi.org/10.5281/zenodo.25020968. **Cómo citar:** ver `CITATION.cff`.

## De qué trata el proyecto

Cuando el acero de una viga se corroe, la viga pierde capacidad. Para decidir si una viga corroída se mantiene, se restringe o se refuerza, el ingeniero suele aplicar el método de flexión de la Norma E.060 y el ACI 318 descontando el acero perdido, sin saber cuánto se equivoca ese cálculo.

Este proyecto usa una base abierta de **804 ensayos reales de vigas corroídas** (54 programas experimentales de 14 países) para:

1. medir el error del método normativo y proponer un factor de corrección práctico;
2. entrenar modelos de aprendizaje automático validados con programas experimentales que no vieron durante el entrenamiento;
3. estimar un **límite inferior confiable** de la capacidad residual mediante predicción conformal.

La propuesta completa está en [`docs/Propuesta_inicial_vigas_corroidas_IA.pdf`](docs/Propuesta_inicial_vigas_corroidas_IA.pdf) y las hipótesis, registradas con fecha antes de cualquier análisis inferencial, en [`docs/hipotesis_registradas.md`](docs/hipotesis_registradas.md).

## Cómo abrir el proyecto

**Requisitos:** R 4.2 o superior, RStudio y Quarto (incluido en las versiones recientes de RStudio).

1. Descarga o clona este repositorio.
2. Abre el archivo **`vigas-corroidas-ia.Rproj`** con doble clic. RStudio se abrirá con la carpeta del proyecto como directorio de trabajo.
3. Instala los paquetes la primera vez (en la consola de RStudio):

   ```r
   install.packages(c("readr", "dplyr", "stringr", "tidyr", "ggplot2",
                      "ranger", "writexl", "knitr", "rmarkdown"))
   ```

4. Ejecuta, en este orden, `R/04_preparacion_datos.R` (genera el dataset curado) y `R/05_diccionario_datos.R` (genera el diccionario). Ambos se ejecutan de inicio a fin con **Source**.
5. Abre `reporte_unidad1.qmd` y pulsa **Render** para obtener el reporte del producto de la Unidad I.

Los scripts `01` a `03` corresponden a las exploraciones de las sesiones 1 y 3.

### Unidad II (sesiones 5 y 6)

1. Ejecuta `R/06_datos_unidad2.R`: genera `data/processed/vigas_unidad2.csv`.
2. En Google Colab, abre los cuadernos de `notebooks/` y sube a su panel Archivos el CSV (y, para los complementos, `grupos_programa_unidad2.csv` y `comparacion_mi_dataset.csv`):
   - `S56_tarea1_B6_vigas.ipynb` — tarea 1 (tabla de modelos);
   - `S56_red_con_mis_datos.ipynb` — tarea 4 (red neuronal);
   - `S56_complementos_figuras.ipynb` — figuras y validación por programa;
   - `S56_mini_RAG_vigas.ipynb` — mini-RAG opcional.
3. Los resultados quedan en `resultados/` y las figuras en `figures/unidad2/`. El documento de entrega está en `docs/Unidad2_Matto_Edgar.docx`.

Todas las rutas son relativas a la carpeta del proyecto, por lo que funciona en cualquier computadora sin cambiar nada.

### Avance del artículo (H1, H2 y H3)

1. Instala las librerías de Python: `pip install -r requirements.txt`.
2. Abre `notebooks/S910_H1_H2_H3_avance_articulo.ipynb` y cambia la variable `P` a la carpeta del repositorio. El cuaderno corrige fy0 en 8 vigas (decisión D30), prueba H1 dejando fuera un programa a la vez, y H2 y H3 con validación aleatoria y por programa (10 repeticiones; la celda de H3 tarda unos 16 minutos).
3. Las tablas quedan en `resultados/articulo/` y las figuras en `figures/articulo/`. El resultado de cada hipótesis está registrado con fecha en `docs/hipotesis_registradas.md`.

### Artículo final: análisis exploratorios (v4.0.0)

1. Ejecuta primero `notebooks/S910_H1_H2_H3_avance_articulo.ipynb`, que deja en `.cache/` las vigas con fy0 corregida y la matriz de predictores.
2. Abre `notebooks/S1112_analisis_exploratorios_articulo_final.ipynb`. Contiene tres análisis exploratorios, no registrados de antemano, adaptados de los laboratorios 4 y de predicción conformal del curso:
   - la prueba de variables sustitutas (¿se reconoce el laboratorio a partir de la viga?);
   - la auditoría de cobertura del límite inferior por banda de pérdida de masa y método de corrosión, con un umbral por banda y su costo;
   - el triaje conformal («sobrestima», «no sobrestima», «no estoy seguro»). La celda principal tarda unos 12 minutos.
3. Las tablas quedan en `resultados/articulo/` y la figura en `figures/articulo/fig_equidad_cobertura_por_banda.png`.

## Estructura

```
vigas-corroidas-ia/
├── vigas-corroidas-ia.Rproj      proyecto de RStudio
├── propuesta.qmd                 documento inicial de Quarto (sesión 1)
├── reporte_unidad1.qmd / .html   producto de la Unidad I
├── referencias.bib               referencias en formato BibTeX
├── README.md                     este archivo
├── CHANGELOG.md                  registro de cambios
├── LICENSE                       MIT (código) y nota de CC BY 4.0 (datos)
├── CITATION.cff / .zenodo.json   cómo citar y metadatos para el DOI de Zenodo
├── requirements.txt              versiones de Python del cuaderno S910
├── R/
│   ├── funciones.R               funciones compartidas (momento normativo, etc.)
│   ├── 01_exploracion_inicial.R  exploración inicial (sesión 1)
│   ├── 02_pca_exploratorio.R     PCA exploratorio (sesión 3)
│   ├── 03_comparacion_con_sin_pca.R  modelos con y sin PCA (sesión 3)
│   ├── 04_preparacion_datos.R    datos crudos → dataset curado
│   ├── 05_diccionario_datos.R    diccionario de datos
│   └── 06_datos_unidad2.R        archivo de modelado de la Unidad II
├── data/
│   ├── raw/                      base original, sin modificar (ver LEEME.md)
│   ├── external/                 tabla de los 54 programas experimentales con DOI
│   └── processed/                dataset curado (697 vigas, 77 variables)
├── notebooks/                    cuadernos de Colab de la Unidad II
├── resultados/                   tablas de resultados de la Unidad II
├── figures/                      figuras generadas por el código
└── docs/
    ├── Propuesta_inicial_vigas_corroidas_IA.pdf
    ├── hipotesis_registradas.md
    ├── diccionario_datos.xlsx    diccionario del dataset curado
    ├── metadatos_variables.csv   descripciones que alimentan el diccionario
    └── registro_decisiones.csv   24 decisiones con justificación, alternativa y efecto
```

## Datos

Matthews, B., Palermo, A., & Scott, A. (2023). *Monotonic flexural testing of corroded reinforced concrete beams database* (Versión 1.0.0) [Conjunto de datos]. Zenodo. https://doi.org/10.5281/zenodo.8062007

La base se distribuye bajo licencia **CC BY 4.0**, que permite usarla y redistribuirla citando a los autores e indicando los cambios realizados. La copia original está en `data/raw/` y **nunca se modifica**; todos los cambios se hacen por código y se registran en `docs/registro_decisiones.csv`. La base no contiene datos personales.

## Uso de inteligencia artificial

En la elaboración de este proyecto se utiliza un asistente de IA generativa como apoyo para buscar y verificar literatura, explorar los datos, escribir código y redactar borradores. Las cifras se calculan directamente sobre la base, las referencias se verifican en sus fuentes, y las decisiones y la revisión final son responsabilidad del autor.
