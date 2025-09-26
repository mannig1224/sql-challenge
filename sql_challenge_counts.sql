SELECT
    ss.id   AS snapshot_squad_id,
    ss.name AS snapshot_squad_name,
    COUNT(*) FILTER (WHERE sri.value = 1) AS one_count,
    COUNT(*) FILTER (WHERE sri.value = 2) AS two_count,
    COUNT(*) FILTER (WHERE sri.value = 3) AS three_count,
    COUNT(DISTINCT sr.id) AS team_size,
    ROUND(
        (COUNT(*) FILTER (WHERE sri.value = 3)::decimal * 100.0) /
        NULLIF(COUNT(*) FILTER (WHERE sri.value IN (1,2,3)), 0),
        1
    ) AS score,
    sri.factor_id,
    f.name AS factor_name
FROM snapshot_squads ss
JOIN snapshot_requests sr
    ON ss.id = sr.snapshot_squad_id
JOIN snapshot_responses sresp
    ON sr.snapshot_response_id = sresp.id
JOIN snapshot_response_items sri
    ON sresp.id = sri.snapshot_response_id
JOIN factors f
    ON sri.factor_id = f.id
WHERE ss.snapshot_id = 2849
  AND sri.factor_id = 223  
GROUP BY ss.id, ss.name, sri.factor_id, f.name
ORDER BY ss.name
LIMIT 100;
