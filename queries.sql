-- P2 Queries — run after schema.sql + sample_data.sql


-- Query 1: All active shows at a given theatre on a given date
--
-- list down all the shows on a given date at a given theatre
-- along with their respective show timings"
--
-- Set @theatre_id and @show_date before running.

SET @theatre_id = 1;            -- the theatre to query (e.g. 1 = PVR Chennai)
SET @show_date  = CURDATE();    -- the selected date  (e.g. '2026-04-23')

SELECT
    m.title            AS movie_title,
    m.language,
    m.duration_minutes,
    m.genre,
    m.rating,
    sc.screen_name,
    sc.screen_type,
    s.show_time,
    s.base_price,
    s.status
FROM `show` s
JOIN movie   m  ON s.movie_id    = m.movie_id
JOIN screen  sc ON s.screen_id   = sc.screen_id
JOIN theatre t  ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = @theatre_id
  AND s.show_date  = @show_date
  AND s.status NOT IN ('CANCELLED', 'COMPLETED')
ORDER BY s.show_time;


-- ─────────────────────────────────────────────────────────────────────────────

-- Query 2 : Available seats for a specific show
-- Set @show_id before running.

SET @show_id = 1;

SELECT
    s.seat_id,
    s.row_label,
    s.seat_number,
    s.seat_type,
    sh.base_price
FROM seat s
JOIN screen sc ON s.screen_id  = sc.screen_id
JOIN `show` sh ON sh.screen_id = sc.screen_id
WHERE sh.show_id = @show_id
  AND s.seat_id NOT IN (
      SELECT seat_id FROM booking_seat WHERE show_id = @show_id
  )
ORDER BY s.row_label, s.seat_number;

-- ─────────────────────────────────────────────────────────────────────────────
-- Query 3: All active shows at a theatre over the next 7 days
--
-- Supports the "view next 7 dates"
-- Returns every active show from today through today + 6 days,
-- Set @theatre_id before running.

SET @theatre_id = 1;

SELECT
    s.show_date,
    m.title            AS movie_title,
    m.language,
    m.duration_minutes,
    m.genre,
    m.rating,
    sc.screen_name,
    sc.screen_type,
    s.show_time,
    s.base_price,
    s.status
FROM `show` s
JOIN movie   m  ON s.movie_id    = m.movie_id
JOIN screen  sc ON s.screen_id   = sc.screen_id
JOIN theatre t  ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = @theatre_id
  AND s.show_date  BETWEEN CURDATE() AND CURDATE() + INTERVAL 6 DAY
  AND s.status NOT IN ('CANCELLED', 'COMPLETED')
ORDER BY s.show_date, s.show_time;
