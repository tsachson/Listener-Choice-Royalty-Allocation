/*
# Add "Human vs. AI Authorship" song characteristic

1. Modified Tables
- `songs`: adds a new `authorship` text column describing how the song was created.
  Possible values: '100% AI Generated', 'Hybrid Human / AI Generated', '100% Human Generated'.
2. Data
- Existing songs are assigned a deterministic, roughly representative mix:
  50% 100% Human Generated, 30% 100% AI Generated, 20% Hybrid Human / AI Generated
  (assigned by song id order so results are stable across re-runs).
3. Security
- No changes: the existing RLS policies and grants on `songs` continue to apply.
*/

ALTER TABLE songs ADD COLUMN IF NOT EXISTS authorship text;

WITH numbered AS (
  SELECT id, row_number() OVER (ORDER BY id) AS rn
  FROM songs
)
UPDATE songs s
SET authorship = CASE
  WHEN n.rn % 10 < 5 THEN '100% Human Generated'
  WHEN n.rn % 10 < 8 THEN '100% AI Generated'
  ELSE 'Hybrid Human / AI Generated'
END
FROM numbered n
WHERE s.id = n.id AND s.authorship IS NULL;

ALTER TABLE songs ALTER COLUMN authorship SET DEFAULT '100% Human Generated';
ALTER TABLE songs ALTER COLUMN authorship SET NOT NULL;
