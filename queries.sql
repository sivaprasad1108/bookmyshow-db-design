-- ============================================================
-- BookMyShow DB Design — P2: Queries (MySQL)
-- Run AFTER schema.sql and sample_data.sql
-- ============================================================


-- ============================================================
-- P2 — Query 1 (Core)
-- Fetch all active shows for a given theatre on a given date.
-- Returns: movie title, language, duration, genre, rating,
--          screen name, screen type, show time, base price
--
-- HOW TO USE:
--   Replace the values on the last two WHERE lines with
--   the desired theatre_id and date before running.
-- ============================================================

SELECT
    m.title             AS movie_title,
    m.language,
    m.duration_minutes,
    m.genre,
    m.rating,
    sc.screen_name,
    sc.screen_type,
    s.show_date,
    s.show_time,
    s.base_price,
    s.status
FROM `show` s
JOIN movie   m  ON s.movie_id   = m.movie_id
JOIN screen  sc ON s.screen_id  = sc.screen_id
JOIN theatre t  ON sc.theatre_id = t.theatre_id
WHERE t.theatre_id = 1              -- replace with desired theatre_id
  AND s.show_date  = CURDATE()      -- replace with desired date, e.g. '2026-04-20'
  AND s.status NOT IN ('CANCELLED', 'COMPLETED')
ORDER BY s.show_time;


-- ============================================================
-- P2 — Query 2 (Bonus)
-- Fetch available (unbooked) seats for a specific show.
-- Useful for rendering a seat map before checkout.
--
-- HOW TO USE:
--   Replace show_id value in the WHERE clause.
-- ============================================================

SELECT
    s.seat_id,
    s.row_label,
    s.seat_number,
    s.seat_type,
    sh.base_price AS show_base_price
FROM seat s
JOIN screen sc ON s.screen_id = sc.screen_id
JOIN `show` sh ON sh.screen_id = sc.screen_id
WHERE sh.show_id = 1                -- replace with desired show_id
  AND s.seat_id NOT IN (
      SELECT bs.seat_id
      FROM booking_seat bs
      WHERE bs.show_id = 1          -- keep this in sync with the value above
  )
ORDER BY s.row_label, s.seat_number;
