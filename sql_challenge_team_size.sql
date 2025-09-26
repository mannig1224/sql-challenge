SELECT
    ss.id   AS snapshot_squad_id,
    ss.name AS snapshot_squad_name,
    COUNT(DISTINCT sr.id) AS team_size
FROM snapshot_squads ss
LEFT JOIN snapshot_requests sr
    ON ss.id = sr.snapshot_squad_id
WHERE ss.snapshot_id = 2849
GROUP BY ss.id, ss.name
ORDER BY ss.name
LIMIT 20;
