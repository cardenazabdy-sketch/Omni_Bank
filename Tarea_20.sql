WITH RECURSIVE jerarquia AS ( SELECT unit_id,parent_unit_id,0 AS depth
FROM core.review_units
WHERE parent_unit_id IS NULL
UNION ALL
SELECT h.unit_id,h.parent_unit_id,j.depth+1
FROM core.review_units h JOIN jerarquia j ON h.parent_unit_id=j.unit_id
) CYCLE unit_id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows,
       MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM jerarquia;

WITH RECURSIVE edges(origin,destination) AS ( VALUES (1,2),(2,3),(3,1),(1,4)
),route(node,depth) AS (SELECT 1,0
 UNION ALL
SELECT e.destination,r.depth+1 FROM edges e JOIN route r ON e.origin=r.node
) CYCLE node SET is_cycle USING path
SELECT COUNT(*) AS visited_rows,
       MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM route;


/* Explicación: Porque cero ciclos en el catálogo real no demuestran que la consulta de prueba sea innecesaria, ya que nos permite comprobar qué sucede cuando se repite un nodo y asegurarnos de que `CYCLE` lo detecte para evitar que el recorrido continúe sin terminar. */
