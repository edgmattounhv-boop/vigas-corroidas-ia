# Datos originales — no modificar

Los archivos de esta carpeta son la copia exacta de la base publicada por sus autores. **No se editan nunca.** Toda transformación se hace por código y se guarda en `data/processed/`.

## Procedencia

| Campo | Valor |
|---|---|
| Título | Monotonic Flexural Testing of Corroded Reinforced Concrete Beams Database |
| Autores | Benjamin Matthews, Alessandro Palermo, Allan Scott (University of Canterbury) |
| Versión | 1.0.0 (publicada el 20 de junio de 2023) |
| Repositorio | Zenodo |
| DOI | https://doi.org/10.5281/zenodo.8062007 |
| Licencia | Creative Commons Atribución 4.0 Internacional (CC BY 4.0) |
| Fecha de descarga | 2026-11-14 |
| Descargado por | Edgar Grimaldo Matto Pablo |

## Archivos

| Archivo | Contenido | MD5 |
|---|---|---|
| `Database.csv` | 804 ensayos de vigas (el archivo trae además filas y columnas vacías: 906 × 80) | `aadaa12311cb4a09703337aca90b6dc7` |
| `Database_Key.pdf` | Manual de nomenclatura, supuestos y ecuaciones de los autores | `7b67fff0b9f774d50811e53619fd0609` |

La suma MD5 permite comprobar que el archivo no ha cambiado. En R: `tools::md5sum("data/raw/Database.csv")`.

## Advertencias conocidas

- Según la ficha de Zenodo, los autores marcaron con color las celdas no reportadas en los artículos originales. El CSV no conserva colores, por lo que esa marca se perdió; parte de la información sobrevive como texto libre en la columna `Extra Notes`.
- La resistencia del acero corroído (`fy`, `fsu`) fue estimada por los autores con un modelo empírico, no medida.
- La resistencia del concreto se midió en cubos en 350 vigas.

## Cita

Matthews, B., Palermo, A., & Scott, A. (2023). *Monotonic flexural testing of corroded reinforced concrete beams database* (Versión 1.0.0) [Conjunto de datos]. Zenodo. https://doi.org/10.5281/zenodo.8062007
