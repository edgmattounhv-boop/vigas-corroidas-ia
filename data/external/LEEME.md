# Tabla de programas experimentales

`programas_experimentales.csv` asocia cada uno de los 54 programas experimentales de la base de Matthews et al. (2023) con el artículo que publicó sus ensayos. Es una fuente construida en este proyecto y se une a la base por la columna `programa` (relación muchos a uno; decisión D16).

| Columna | Contenido |
|---|---|
| programa_id | Código P01–P54, en orden alfabético del programa |
| programa | Autor y año, tal como aparecen en la base (corregido «Hu et al. (2019)») |
| anio | Año del programa según la base |
| autores | Autores del artículo |
| titulo, revista, volumen_paginas | Referencia del artículo de origen |
| doi | DOI del artículo, si existe y fue verificado |
| estado_verificacion | `verificado (DOI confirmado en fuente en línea)` o `referencia según Matthews et al. (2024); DOI no localizado` |

**Método de verificación:** las referencias completas (autores, título, revista, volumen y páginas) se tomaron de la lista bibliográfica de Matthews et al. (2024), https://doi.org/10.1016/j.dibe.2024.100527, que cita los 54 programas. El DOI de cada artículo se confirmó en el portal del editor o en bases bibliográficas en línea (Structurae, ACI Concrete Abstracts, J-STAGE, MDPI, De Gruyter, repositorios institucionales). Resultado: 40 programas con DOI confirmado y 14 sin DOI localizado (actas de congreso, capítulos de libro o artículos cuyo DOI no se encontró).
