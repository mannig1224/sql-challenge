SELECT
    ss.id   AS snapshot_squad_id,
    ss.name AS snapshot_squad_name,
    STRING_AGG(parent_ss.name, ' > ' ORDER BY h.generations) AS parents
FROM snapshot_squads ss
JOIN snapshot_squad_hierarchies h
    ON ss.id = h.descendant_id
JOIN snapshot_squads parent_ss
    ON h.ancestor_id = parent_ss.id
WHERE ss.snapshot_id = 2849
GROUP BY ss.id, ss.name
ORDER BY ss.name;
