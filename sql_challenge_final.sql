WITH
selected_subtree AS (
  SELECT DISTINCT h.descendant_id AS snapshot_squad_id
  FROM snapshot_squad_hierarchies h
  WHERE h.ancestor_id IN (57103, 57101)
  UNION
  SELECT UNNEST(ARRAY[57103, 57101])
),
base_squads AS (
  SELECT ss.id, ss.name
  FROM snapshot_squads ss
  WHERE ss.snapshot_id = 2849
    AND ss.id IN (SELECT snapshot_squad_id FROM selected_subtree)
),
hierarchy AS (
  SELECT
    bs.id AS snapshot_squad_id,
    STRING_AGG(parent_ss.name, ' > ' ORDER BY h.generations DESC) AS parents
  FROM base_squads bs
  JOIN snapshot_squad_hierarchies h
    ON bs.id = h.descendant_id
   AND bs.id <> h.ancestor_id
  JOIN snapshot_squads parent_ss
    ON parent_ss.id = h.ancestor_id
  GROUP BY bs.id
),
metrics AS (
  SELECT
    sr.snapshot_squad_id,
    COUNT(DISTINCT sr.id) AS team_size,
    COUNT(*) FILTER (WHERE sri.value = 1) AS one_count,
    COUNT(*) FILTER (WHERE sri.value = 2) AS two_count,
    COUNT(*) FILTER (WHERE sri.value = 3) AS three_count,
    ROUND(
      (COUNT(*) FILTER (WHERE sri.value = 3))::decimal * 100.0
      / NULLIF(COUNT(*) FILTER (WHERE sri.value IN (1,2,3)), 0),
      1
    ) AS score
  FROM base_squads bs
  JOIN snapshot_requests sr
    ON sr.snapshot_squad_id = bs.id
  LEFT JOIN snapshot_responses sresp
    ON sresp.id = sr.snapshot_response_id
  LEFT JOIN snapshot_response_items sri
    ON sri.snapshot_response_id = sresp.id
   AND sri.factor_id = 223
  GROUP BY sr.snapshot_squad_id
),
factor AS (
  SELECT f.id AS factor_id, f.name AS factor_name
  FROM factors f
  WHERE f.id = 223
),
benchmark AS (
  SELECT
    bf.factor_id,
    bf.p_50 AS benchmark_p50,
    bf.p_75 AS benchmark_p75,
    bf.p_90 AS benchmark_p90
  FROM benchmark_factors bf
  WHERE bf.factor_id = 223
    AND bf.benchmark_segment_id = 1
)
SELECT
  bs.id AS snapshot_squad_id,
  bs.name AS snapshot_squad_name,
  h.parents,
  m.score,
  m.one_count,
  m.two_count,
  m.three_count,
  m.team_size,
  f.factor_id,
  f.factor_name,
  b.benchmark_p50,
  b.benchmark_p75,
  b.benchmark_p90
FROM base_squads bs
LEFT JOIN hierarchy h  ON h.snapshot_squad_id = bs.id
LEFT JOIN metrics  m   ON m.snapshot_squad_id = bs.id
CROSS JOIN factor  f
LEFT JOIN benchmark b  ON b.factor_id = f.factor_id
ORDER BY bs.name;
