SELECT s.relname AS table_name, s.indexrelname AS index_name, s.idx_scan,
       pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes AS s
WHERE s.schemaname IN ('core', 'account')
ORDER BY s.idx_scan, pg_relation_size(s.indexrelid) DESC;

SELECT c.conrelid::regclass AS table_name, c.conname AS fk_name,
       pg_get_constraintdef(c.oid) AS fk_definition
FROM pg_constraint AS c
WHERE c.contype = 'f'
  AND c.connamespace IN ('core'::regnamespace, 'account'::regnamespace)
  AND NOT EXISTS (SELECT NULL FROM pg_index AS i
                  WHERE i.indrelid = c.conrelid AND i.indkey[0] = c.conkey[1])
ORDER BY table_name, fk_name;
