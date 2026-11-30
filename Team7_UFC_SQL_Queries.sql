-- Team 7 | Group Capstone Project | UFC Fighters Statistics
-- SQL script (SQLite) used in Part B of the Colab notebook (Steps 136 to 155)
-- Tables are loaded from the cleaned data in Step 137.

-- ======================================================================
-- Step 136 | Create four linked tables with primary and foreign keys
-- ======================================================================
DROP TABLE IF EXISTS ufc_stats;
DROP TABLE IF EXISTS body;
DROP TABLE IF EXISTS fighters;
DROP TABLE IF EXISTS weight_classes;

CREATE TABLE weight_classes (
    class_id      INTEGER PRIMARY KEY,
    class_name    TEXT NOT NULL,
    upper_kg      REAL                         -- NULL = no upper limit / unknown
);

CREATE TABLE fighters (
    fighter_id    TEXT PRIMARY KEY,
    fighter_name  TEXT NOT NULL,
    nickname      TEXT,
    stance        TEXT,
    date_of_birth DATE,                        -- NULL = not recorded
    wins          INTEGER NOT NULL,
    losses        INTEGER NOT NULL,
    draws         INTEGER NOT NULL,
    class_id      INTEGER REFERENCES weight_classes(class_id)
);

CREATE TABLE body (
    fighter_id    TEXT PRIMARY KEY REFERENCES fighters(fighter_id),
    height_cm     REAL,
    weight_kg     REAL,
    reach_cm      REAL                         -- NULL = not recorded
);

CREATE TABLE ufc_stats (
    fighter_id         TEXT PRIMARY KEY REFERENCES fighters(fighter_id),
    strikes_landed_pm  REAL,
    strike_accuracy    REAL,
    strikes_absorbed_pm REAL,
    strike_defence     REAL,
    takedowns_per15    REAL,
    takedown_accuracy  REAL,
    takedown_defence   REAL,
    subs_per15         REAL
);

SELECT name FROM sqlite_master WHERE type = 'table';

-- ======================================================================
-- Step 137 | Load the cleaned data into the tables
-- ======================================================================
SELECT 'weight_classes' AS table_name, COUNT(*) AS row_count FROM weight_classes
     UNION ALL SELECT 'fighters', COUNT(*) FROM fighters
     UNION ALL SELECT 'body', COUNT(*) FROM body
     UNION ALL SELECT 'ufc_stats', COUNT(*) FROM ufc_stats;

-- ======================================================================
-- Step 138 | SELECT and ORDER BY - the ten most experienced fighters
-- ======================================================================
SELECT fighter_name,
       wins, losses, draws,
       wins + losses + draws AS total_fights
FROM fighters
ORDER BY total_fights DESC
LIMIT 10;

-- ======================================================================
-- Step 139 | WHERE - southpaws with 20 or more wins
-- ======================================================================
SELECT fighter_name, stance, wins, losses
FROM fighters
WHERE stance = 'Southpaw'
  AND wins >= 20
ORDER BY wins DESC
LIMIT 10;

-- ======================================================================
-- Step 140 | Calculated column - best win rates with at least 15 fights
-- ======================================================================
SELECT fighter_name,
       wins || '-' || losses || '-' || draws AS record,
       ROUND(100.0 * wins / (wins + losses + draws), 1) AS win_rate_pct
FROM fighters
WHERE wins + losses + draws >= 15
ORDER BY win_rate_pct DESC, wins DESC
LIMIT 10;

-- ======================================================================
-- Step 141 | AND / OR - switch or southpaw fighters who are unbeaten
-- ======================================================================
SELECT fighter_name, stance, wins, losses
FROM fighters
WHERE (stance = 'Switch' OR stance = 'Southpaw')
  AND losses = 0
  AND wins >= 8
ORDER BY wins DESC;

-- ======================================================================
-- Step 142 | IN - fighters in the three lightest divisions
-- ======================================================================
SELECT class_id,
       (SELECT class_name FROM weight_classes w WHERE w.class_id = f.class_id) AS division,
       COUNT(*) AS fighters
FROM fighters f
WHERE class_id IN (1, 2, 3)
GROUP BY class_id;

-- ======================================================================
-- Step 143 | BETWEEN - tall fighters with long reach
-- ======================================================================
SELECT f.fighter_name, b.height_cm, b.reach_cm, b.weight_kg
FROM fighters f
JOIN body b ON f.fighter_id = b.fighter_id
WHERE b.height_cm BETWEEN 190 AND 200
  AND b.reach_cm > 200
ORDER BY b.reach_cm DESC
LIMIT 10;

-- ======================================================================
-- Step 144 | LIKE - nicknames that start with 'The'
-- ======================================================================
SELECT COUNT(*) AS the_nicknames,
       (SELECT COUNT(*) FROM fighters WHERE nickname IS NOT NULL) AS all_nicknames
FROM fighters
WHERE nickname LIKE 'The %';

-- ======================================================================
-- Step 145 | NULL handling - IS NULL and COALESCE
-- ======================================================================
SELECT SUM(CASE WHEN reach_cm  IS NULL THEN 1 ELSE 0 END) AS missing_reach,
       SUM(CASE WHEN height_cm IS NULL THEN 1 ELSE 0 END) AS missing_height,
       SUM(CASE WHEN weight_kg IS NULL THEN 1 ELSE 0 END) AS missing_weight,
       COUNT(*) AS fighters
FROM body;

SELECT f.fighter_name, COALESCE(f.nickname, 'No nickname') AS nickname, COALESCE(b.reach_cm, 'Not recorded') AS reach_cm
FROM fighters f JOIN body b ON f.fighter_id = b.fighter_id
LIMIT 5;

-- ======================================================================
-- Step 146 | Aggregates for the whole roster
-- ======================================================================
SELECT COUNT(*)            AS fighters,
       SUM(wins)           AS total_wins,
       ROUND(AVG(wins), 1) AS avg_wins,
       MIN(wins)           AS min_wins,
       MAX(wins)           AS max_wins
FROM fighters;

-- ======================================================================
-- Step 147 | GROUP BY - fighters and average record by stance
-- ======================================================================
SELECT stance,
       COUNT(*) AS fighters,
       ROUND(AVG(100.0 * wins / NULLIF(wins + losses + draws, 0)), 1) AS avg_win_rate_pct
FROM fighters
GROUP BY stance
ORDER BY fighters DESC;

-- ======================================================================
-- Step 148 | HAVING - stances with at least 100 fighters
-- ======================================================================
SELECT stance,
       COUNT(*) AS fighters,
       ROUND(AVG(100.0 * wins / NULLIF(wins + losses + draws, 0)), 1) AS avg_win_rate_pct
FROM fighters
GROUP BY stance
HAVING COUNT(*) >= 100
ORDER BY avg_win_rate_pct DESC;

-- ======================================================================
-- Step 149 | CASE WHEN - experience bands
-- ======================================================================
SELECT CASE
         WHEN wins + losses + draws < 10 THEN '1. Newcomer (under 10 fights)'
         WHEN wins + losses + draws < 20 THEN '2. Regular (10-19 fights)'
         ELSE '3. Veteran (20+ fights)'
       END AS experience_band,
       COUNT(*) AS fighters,
       ROUND(AVG(100.0 * wins / NULLIF(wins + losses + draws, 0)), 1) AS avg_win_rate_pct
FROM fighters
GROUP BY experience_band
ORDER BY experience_band;

-- ======================================================================
-- Step 150 | INNER JOIN - average striking by weight class
-- ======================================================================
SELECT w.class_name,
       COUNT(*)                          AS fighters_with_stats,
       ROUND(AVG(s.strikes_landed_pm), 2) AS avg_strikes_landed,
       ROUND(AVG(s.strike_accuracy), 1)   AS avg_accuracy_pct,
       ROUND(AVG(s.takedowns_per15), 2)   AS avg_takedowns
FROM fighters f
INNER JOIN ufc_stats s      ON f.fighter_id = s.fighter_id
INNER JOIN weight_classes w ON f.class_id = w.class_id
GROUP BY w.class_name
HAVING COUNT(*) >= 30
ORDER BY avg_strikes_landed DESC;

-- ======================================================================
-- Step 151 | LEFT JOIN - fighters with no UFC stats
-- ======================================================================
SELECT COUNT(*) AS fighters_without_ufc_stats
FROM fighters f
LEFT JOIN ufc_stats s ON f.fighter_id = s.fighter_id
WHERE s.fighter_id IS NULL;

SELECT f.fighter_name, f.wins, f.losses
FROM fighters f
LEFT JOIN ufc_stats s ON f.fighter_id = s.fighter_id
WHERE s.fighter_id IS NULL
ORDER BY f.wins DESC
LIMIT 5;

-- ======================================================================
-- Step 152 | Three-table JOIN with a subquery - prospect shortlist
-- ======================================================================
SELECT f.fighter_name,
       w.class_name,
       f.wins || '-' || f.losses || '-' || f.draws AS record,
       ROUND(s.strikes_landed_pm - s.strikes_absorbed_pm, 2) AS strike_differential,
       s.takedown_defence,
       CAST((julianday('2026-11-29') - julianday(f.date_of_birth)) / 365.25 AS INTEGER) AS age
FROM fighters f
JOIN ufc_stats s      ON f.fighter_id = s.fighter_id
JOIN weight_classes w ON f.class_id = w.class_id
WHERE f.date_of_birth >= '1996-11-29'                       -- under 30 today
  AND f.wins + f.losses + f.draws >= 10
  AND s.takedown_defence >= 70
  AND s.strikes_landed_pm - s.strikes_absorbed_pm >
      (SELECT AVG(strikes_landed_pm - strikes_absorbed_pm) FROM ufc_stats) + 1
ORDER BY strike_differential DESC
LIMIT 10;

-- ======================================================================
-- Step 153 | Export to Python - chart a SQL result
-- ======================================================================
SELECT SUBSTR(w.class_name, 1, INSTR(w.class_name, ' (') - 1) AS division,
       ROUND(AVG(100.0 * f.wins / (f.wins + f.losses + f.draws)), 1) AS avg_win_rate_pct,
       COUNT(*) AS fighters
FROM fighters f
JOIN weight_classes w ON f.class_id = w.class_id
WHERE f.wins + f.losses + f.draws >= 5 AND w.class_id <= 9
GROUP BY w.class_id
ORDER BY w.class_id;

-- ======================================================================
-- Step 154 | Check SQL against Pandas
-- ======================================================================
SELECT COUNT(*) AS n FROM fighters WHERE stance = 'Southpaw' AND wins >= 20;

SELECT AVG(strikes_landed_pm) AS a FROM ufc_stats;

-- ======================================================================
-- Step 155 | AI-assisted SQL check - find and fix an error
-- ======================================================================
-- Broken query (fails on purpose):
SELECT fighter_name, wins
FROM fighters
WHERE stance = Southpaw
ORDER BY wins DESC
LIMIT 5;

-- Fixed query:
SELECT fighter_name, wins
FROM fighters
WHERE stance = 'Southpaw'
ORDER BY wins DESC
LIMIT 5;
