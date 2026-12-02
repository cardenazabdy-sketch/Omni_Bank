CREATE TABLE IF NOT EXISTS core.review_units (
    unit_id integer PRIMARY KEY,
    parent_unit_id integer REFERENCES core.review_units(unit_id),
    unit_name text NOT NULL );
INSERT INTO core.review_units(unit_id, parent_unit_id, unit_name)
VALUES (1, NULL, 'Central'), (2, 1, 'Revisión norte'), (3, 1, 'Revisión sur'), (4, 2, 'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

WITH RECURSIVE arbol AS (
SELECT unit_id,parent_unit_id,unit_name,0 AS depth,ARRAY[unit_id] AS route
FROM core.review_units WHERE parent_unit_id IS NULL
UNION ALL
SELECT u.unit_id, u.parent_unit_id, u.unit_name, a.depth + 1,a.route || u.unit_id
FROM core.review_units u JOIN arbol a ON u.parent_unit_id = a.unit_id )
SELECT unit_id, parent_unit_id, unit_name, depth, route, LPAD(unit_name, LENGTH(unit_name) + depth * 2, ' ') AS label
FROM arbol ORDER BY route;
