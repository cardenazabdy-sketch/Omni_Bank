WITH RECURSIVE unidad_ascendente AS (
SELECT unit_id,parent_unit_id,unit_name,0 AS profundidad
FROM core.review_units WHERE unit_id = 4
UNION ALL
SELECT p.unit_id,p.parent_unit_id,p.unit_name,unidad_ascendente.profundidad+1
FROM unidad_ascendente 
INNER JOIN core.review_units AS p ON p.unit_id = unidad_ascendente.parent_unit_id
)
SELECT unit_id,unit_name,profundidad
FROM unidad_ascendente ORDER BY profundidad;

/* Explicación: La profundidad cero pertenece a la unidad inicial, no a la raíz, porque el recorrido comienza desde la unidad 4 y va subiendo hasta llegar a Central. */
/*Interpretación de las profundidades:
- Profundidad 0: Corresponde a la unidad 4 (Equipo de cuentas), porque es donde comienza el recorrido.
- Profundidad 1: Corresponde a la unidad 2 (Revisión norte), porque es el padre directo de la unidad 4.
- Profundidad 2: Corresponde a la unidad 1 (Central), porque es el padre de la unidad 2 y representa la raíz.
Condición de terminación: El recorrido termina cuando parent_unit_id tiene un valor NULL, porque significa que ya no existe otra unidad padre. En este caso, sucede al llegar a Central. */
