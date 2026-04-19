-- P2 Queries — run after schema.sql + sample_data.sql


-- Query 1: all active shows at a theatre on a given date
-- change theatre_id and show_date as needed

SELECT
    m.title AS movie_title,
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
WHERE t.theatre_id = 1
  AND s.show_date  = CURDATE()
  AND s.status NOT IN ('CANCELLED', 'COMPLETED')
ORDER BY s.show_time;


-- Query 2 (bonus): available seats for a specific show
-- change show_id as needed

SELECT
    s.seat_id,
    s.row_label,
    s.seat_number,
    s.seat_type,
    sh.base_price
FROM seat s
JOIN screen sc ON s.screen_id  = sc.screen_id
JOIN `show` sh ON sh.screen_id = sc.screen_id
WHERE sh.show_id = 1
  AND s.seat_id NOT IN (
      SELECT seat_id FROM booking_seat WHERE show_id = 1
  )
ORDER BY s.row_label, s.seat_number;
