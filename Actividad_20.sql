WITH RECURSIVE edges(origin, destination) AS (
VALUES (1,2),(2,3),(3,1),(1,4)
),route (node, depth) AS (
SELECT 1, 0
UNION ALL
SELECT e.destination, r.depth + 1
FROM edges e JOIN route r ON e.origin = r.node
) CYCLE node SET is_cycle USING route
SELECT node, depth, is_cycle, route
FROM route
ORDER BY depth, route;

/* Explicación: La fila nodo = 1, profundidad = 3 cierra la ruta porque el recorrido regresa al nodo 1, que ya había visitado (1→2→3→1). CYCLE la marca como ciclo y no sigue avanzando, así que la consulta termina. El catálogo real no necesita alterarse porque el ciclo de prueba se crea aparte con VALUES, sin tocar los datos reales. Esto no representa una red de transferencias bancarias. */
