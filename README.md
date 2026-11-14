# Capacidad residual a flexión de vigas de concreto armado corroídas

**Título provisional:** Evaluación de la capacidad residual a flexión de vigas de concreto armado corroídas con aprendizaje automático: límites inferiores confiables y validación por programa experimental para la toma de decisiones en campo.

**Curso:** Ciencia de datos e IA aplicada · Escuela de Posgrado, Universidad Peruana Unión
**Autor:** Edgar Grimaldo Matto Pablo
**Estado:** propuesta inicial (Sesión 1)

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
   install.packages(c("readr", "dplyr", "stringr", "ggplot2"))
   ```

4. Ejecuta el código de ejemplo: abre `R/01_exploracion_inicial.R` y pulsa **Source**.
5. Para ver el documento del proyecto, abre `propuesta.qmd` y pulsa **Render**.

Todas las rutas son relativas a la carpeta del proyecto, por lo que funciona en cualquier computadora sin cambiar nada.

## Estructura

```
vigas-corroidas-ia/
├── vigas-corroidas-ia.Rproj      proyecto de RStudio
├── propuesta.qmd                 documento inicial de Quarto
├── referencias.bib               referencias en formato BibTeX
├── README.md                     este archivo
├── CHANGELOG.md                  registro de cambios
├── R/
│   └── 01_exploracion_inicial.R  código de ejemplo: lectura y diagnóstico rápido
├── data/
│   ├── raw/                      base original, sin modificar (ver LEEME.md)
│   └── processed/                datos curados (se llenará en la Sesión 2)
├── figures/                      figuras generadas por el código
└── docs/
    ├── Propuesta_inicial_vigas_corroidas_IA.pdf
    ├── hipotesis_registradas.md
    └── registro_decisiones.csv   cada decisión sobre los datos, con su justificación
```

## Datos

Matthews, B., Palermo, A., & Scott, A. (2023). *Monotonic flexural testing of corroded reinforced concrete beams database* (Versión 1.0.0) [Conjunto de datos]. Zenodo. https://doi.org/10.5281/zenodo.8062007

La base se distribuye bajo licencia **CC BY 4.0**, que permite usarla y redistribuirla citando a los autores e indicando los cambios realizados. La copia original está en `data/raw/` y **nunca se modifica**; todos los cambios se hacen por código y se registran en `docs/registro_decisiones.csv`. La base no contiene datos personales.

## Uso de inteligencia artificial

En la elaboración de este proyecto se utiliza un asistente de IA generativa como apoyo para buscar y verificar literatura, explorar los datos, escribir código y redactar borradores. Las cifras se calculan directamente sobre la base, las referencias se verifican en sus fuentes, y las decisiones y la revisión final son responsabilidad del autor.
