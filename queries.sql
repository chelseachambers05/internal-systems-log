-- How many incidents does each system have?
SELECT s.name,
       COUNT(i.incident_id) AS incident_count
FROM systems s
LEFT JOIN incidents i ON i.system_id = s.system_id
GROUP BY s.name
ORDER BY incident_count DESC, s.name;

-- Breakdown of incidents by severity
SELECT severity,
       COUNT(*) AS count
FROM incidents
GROUP BY severity
ORDER BY count DESC;

-- Current state distribution (open vs in_progress vs resolved)
SELECT incident_state,
       COUNT(*) AS count
FROM incidents
GROUP BY incident_state
ORDER BY count DESC;

-- Which incidents have the most activity?
SELECT i.incident_id,
       i.summary,
       COUNT(iu.update_id) AS update_count
FROM incidents i
JOIN incident_updates iu ON iu.incident_id = i.incident_id
GROUP BY i.incident_id, i.summary
ORDER BY update_count DESC;


-- Average time to resolution (only resolved incidents)
WITH resolved AS (
    SELECT
        i.incident_id,
        i.opened_at,
        MAX(iu.update_time) AS resolved_time
    FROM incidents i
    JOIN incident_updates iu
      ON iu.incident_id = i.incident_id
    WHERE iu.status_after = 'resolved'
    GROUP BY i.incident_id, i.opened_at
)
SELECT AVG(resolved_time - opened_at) AS avg_time_to_resolve
FROM resolved;

-- Root cause category frequency
SELECT category,
       COUNT(*) AS count
FROM root_causes
GROUP BY category
ORDER BY count DESC;

-- Open incidents that have been sitting for over a day
SELECT incident_id,
       summary,
       opened_at
FROM incidents
WHERE incident_state != 'resolved'
  AND opened_at < NOW() - INTERVAL '1 day'
ORDER BY opened_at;

-- Who is handling the most updates?
SELECT u.full_name,
       COUNT(iu.update_id) AS updates_handled
FROM users u
JOIN incident_updates iu ON iu.updated_by = u.user_id
GROUP BY u.full_name
ORDER BY updates_handled DESC;

-- Which systems take the longest to resolve incidents?
WITH resolved AS (
  SELECT
    i.system_id,
    i.opened_at,
    MAX(iu.update_time) AS resolved_time
  FROM incidents i
  JOIN incident_updates iu ON iu.incident_id = i.incident_id
  WHERE iu.status_after = 'resolved'
  GROUP BY i.incident_id, i.system_id, i.opened_at
)
SELECT
  s.name,
  AVG(resolved_time - opened_at) AS avg_resolution_time
FROM resolved r
JOIN systems s ON s.system_id = r.system_id
GROUP BY s.name
ORDER BY avg_resolution_time DESC;

-- Which incidents still don’t have a root cause?
SELECT
  i.incident_id,
  i.summary,
  i.severity,
  i.incident_state
FROM incidents i
LEFT JOIN root_causes rc ON rc.incident_id = i.incident_id
WHERE rc.incident_id IS NULL
ORDER BY i.severity DESC;

-- Who is currently carrying the most open assignments?
SELECT
  u.full_name,
  COUNT(*) AS open_assignments
FROM users u
JOIN incidents i ON i.assigned_to = u.user_id
WHERE i.incident_state != 'resolved'
GROUP BY u.full_name
ORDER BY open_assignments DESC;




