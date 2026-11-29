# Hipótesis registradas

**Fecha de registro:** 2026-11-14
**Estado de los datos a esta fecha:** solo se ha hecho una exploración descriptiva inicial. No se ha calibrado ningún factor de corrección ni entrenado ningún modelo.

Este archivo fija las hipótesis antes de cualquier análisis inferencial. Su fecha queda respaldada por el historial de commits del repositorio. Si más adelante alguna hipótesis cambia, no se edita este texto: se agrega una sección nueva con la fecha y el motivo del cambio.

## Pregunta principal

¿Qué tan bien estima el método de flexión de la Norma E.060 y del ACI 318 la capacidad residual de las vigas de concreto armado corroídas, y puede un modelo de aprendizaje automático, puesto a prueba con programas experimentales que no vio durante su entrenamiento, ofrecer un límite inferior de esa capacidad en el que el ingeniero pueda confiar para tomar decisiones?

## H1. El error de la norma no es constante: depende del nivel de corrosión

- **Enunciado:** un factor de corrección que varíe con la pérdida de masa se ajusta mejor a los ensayos que un factor único.
- **Fundamento:** la pérdida de masa es un promedio, pero la corrosión por cloruros produce picaduras con pérdidas locales mayores (Zhu & François, 2014) y reduce la ductilidad del acero más que su resistencia (Du et al., 2005).
- **Prueba:** comparar el error de ambos factores en programas experimentales no usados para calibrarlos.
- **Se refuta si:** el factor variable no reduce el error respecto del factor único.

## H2. Validar al azar sobrestima el desempeño de los modelos

- **Enunciado:** un mismo modelo muestra un error menor con validación aleatoria que con validación dejando fuera programas completos.
- **Fundamento:** fuga de información entre vigas de un mismo programa (Kapoor & Narayanan, 2023); la validación por grupos se recomienda en datos con estructura jerárquica (Roberts et al., 2017).
- **Prueba:** comparar el error con validación aleatoria repetida y con validación por programa.
- **Se refuta si:** la diferencia no supera la variación propia entre repeticiones.

## H3. Un límite inferior solo es confiable si se calibra respetando los programas

- **Enunciado:** la predicción conformal calibrada al azar no alcanza la confiabilidad declarada en programas nuevos; la calibrada por programas se acerca a ella.
- **Fundamento:** la garantía de cobertura exige que los datos nuevos sean intercambiables con los de calibración (Lei et al., 2018; Angelopoulos & Bates, 2023).
- **Prueba:** medir la proporción de vigas de programas no vistos cuyo momento experimental supera el límite inferior.
- **Se refuta si:** la calibración aleatoria alcanza la confiabilidad declarada en programas nuevos.

## Lo que ya se había observado al registrar

1. En las 155 vigas de control, la relación momento experimental / momento ACI tiene mediana 1,14 y coeficiente de variación 0,28.
2. Una exploración rápida sugirió que la dispersión de esa relación aumenta con la pérdida de masa.

Por eso H1 se formula sobre el desempeño del factor de corrección en programas no usados para calibrarlo, que aún no se ha evaluado. H2 y H3 se basan solo en la literatura.

## Agregado del 2026-11-28 · Pregunta de trabajo de la Unidad II

Este agregado no modifica las hipótesis anteriores. Para las tareas de las sesiones 5 y 6, la consigna exige una respuesta de dos resultados. Por eso, en esta unidad trabajo una pregunta más acotada, que se desprende de la principal:

> ¿Puede un modelo de aprendizaje automático, a partir de la geometría, los materiales y el nivel de corrosión, identificar las vigas en las que el método de flexión de la Norma E.060 / ACI 318 (con el área corroída y la fluencia original del acero) sobrestima la capacidad residual?

La pregunta principal, el factor de corrección (H1) y los límites inferiores (H3) siguen pendientes para la Unidad III. La comparación entre validación al azar y validación por programa (H2) se adelantó como complemento: ver `notebooks/S56_complementos_figuras.ipynb` y la decisión D29.
