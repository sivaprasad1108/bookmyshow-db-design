-- ============================================================
-- BookMyShow DB Design — Sample Data
-- Run AFTER schema.sql
-- Uses CURDATE() so show dates stay relative to today
-- ============================================================

-- ---------------------------------------------------------------
-- Users
-- ---------------------------------------------------------------
INSERT INTO `user` (name, email, phone) VALUES
    ('Arjun Sharma',    'arjun.sharma@example.com',  '9876543210'),
    ('Priya Nair',      'priya.nair@example.com',    '9123456780');

-- ---------------------------------------------------------------
-- Theatres
-- ---------------------------------------------------------------
INSERT INTO theatre (name, address, city, pincode) VALUES
    ('PVR Cinemas Phoenix',   '142, Velachery Rd, Phoenix MarketCity, Velachery', 'Chennai', '600042'),
    ('INOX Garuda Mall',      '1, Magrath Rd, Ashok Nagar',                       'Bengaluru', '560025');

-- ---------------------------------------------------------------
-- Screens  (2 per theatre)
-- ---------------------------------------------------------------
INSERT INTO screen (theatre_id, screen_name, screen_type, total_seats) VALUES
    (1, 'Screen 1', 'IMAX', 6),
    (1, 'Screen 2', '2D',   6),
    (2, 'Screen A', '3D',   6),
    (2, 'Screen B', '4DX',  6);

-- ---------------------------------------------------------------
-- Seats  (6 per screen: rows A & B, seats 1-3)
-- screen 1  — IMAX: rows A/B, seats 1-3
-- ---------------------------------------------------------------
INSERT INTO seat (screen_id, row_label, seat_number, seat_type) VALUES
    -- Screen 1 (IMAX)
    (1, 'A', 1, 'REGULAR'),   (1, 'A', 2, 'REGULAR'),   (1, 'A', 3, 'REGULAR'),
    (1, 'B', 1, 'RECLINER'),  (1, 'B', 2, 'RECLINER'),  (1, 'B', 3, 'RECLINER'),
    -- Screen 2 (2D)
    (2, 'A', 1, 'REGULAR'),   (2, 'A', 2, 'REGULAR'),   (2, 'A', 3, 'REGULAR'),
    (2, 'B', 1, 'PREMIUM'),   (2, 'B', 2, 'PREMIUM'),   (2, 'B', 3, 'PREMIUM'),
    -- Screen 3 (3D)
    (3, 'A', 1, 'REGULAR'),   (3, 'A', 2, 'REGULAR'),   (3, 'A', 3, 'REGULAR'),
    (3, 'B', 1, 'PREMIUM'),   (3, 'B', 2, 'PREMIUM'),   (3, 'B', 3, 'PREMIUM'),
    -- Screen 4 (4DX)
    (4, 'A', 1, 'REGULAR'),   (4, 'A', 2, 'REGULAR'),   (4, 'A', 3, 'REGULAR'),
    (4, 'B', 1, 'RECLINER'),  (4, 'B', 2, 'RECLINER'),  (4, 'B', 3, 'RECLINER');

-- ---------------------------------------------------------------
-- Movies
-- ---------------------------------------------------------------
INSERT INTO movie (title, language, duration_minutes, genre, rating, release_date, poster_url) VALUES
    ('Kalki 2898 AD',   'Telugu',  181, 'Sci-Fi/Action',  'UA', '2024-06-27', 'https://example.com/posters/kalki.jpg'),
    ('Stree 2',         'Hindi',   135, 'Horror/Comedy',  'UA', '2024-08-15', 'https://example.com/posters/stree2.jpg'),
    ('Kanguva',         'Tamil',   170, 'Action/Fantasy', 'UA', '2024-11-14', 'https://example.com/posters/kanguva.jpg');

-- ---------------------------------------------------------------
-- Shows  (8 shows spread across the next 7 days)
-- theatre 1  → screens 1 & 2   (screen_id 1, 2)
-- theatre 2  → screens 3 & 4   (screen_id 3, 4)
-- ---------------------------------------------------------------
INSERT INTO `show` (movie_id, screen_id, show_date, show_time, base_price, status) VALUES
    -- Theatre 1 today
    (1, 1, CURDATE(),                      '10:00:00', 450.00, 'SCHEDULED'),
    (2, 2, CURDATE(),                      '13:30:00', 220.00, 'SCHEDULED'),
    -- Theatre 1 tomorrow
    (3, 1, CURDATE() + INTERVAL 1 DAY,    '11:00:00', 400.00, 'SCHEDULED'),
    (1, 2, CURDATE() + INTERVAL 1 DAY,    '19:00:00', 250.00, 'SCHEDULED'),
    -- Theatre 2 today
    (2, 3, CURDATE(),                      '10:30:00', 300.00, 'SCHEDULED'),
    (3, 4, CURDATE(),                      '14:00:00', 500.00, 'HOUSEFULL'),
    -- Theatre 2 in 3 days
    (1, 3, CURDATE() + INTERVAL 3 DAY,    '18:00:00', 320.00, 'SCHEDULED'),
    (2, 4, CURDATE() + INTERVAL 6 DAY,    '21:00:00', 480.00, 'SCHEDULED');

-- ---------------------------------------------------------------
-- Bookings
-- ---------------------------------------------------------------
INSERT INTO booking (user_id, show_id, total_amount, status) VALUES
    (1, 1, 900.00,  'CONFIRMED'),   -- Arjun books 2 seats for show 1
    (2, 5, 300.00,  'CONFIRMED');   -- Priya books 1 seat for show 5

-- ---------------------------------------------------------------
-- Booking Seats
-- Booking 1: show_id=1 (Screen 1, IMAX), seats A1 (REGULAR) + B1 (RECLINER)
-- Booking 2: show_id=5 (Screen 3, 3D),   seat  A1 (REGULAR)
-- seat_id mapping: Screen 1 row A seat 1 = seat_id 1, row B seat 1 = seat_id 4
--                  Screen 3 row A seat 1 = seat_id 13
-- ---------------------------------------------------------------
INSERT INTO booking_seat (booking_id, seat_id, show_id, price_paid) VALUES
    (1, 1,  1, 450.00),   -- booking 1, REGULAR seat
    (1, 4,  1, 450.00),   -- booking 1, RECLINER seat (same base_price for this show)
    (2, 13, 5, 300.00);   -- booking 2, REGULAR seat
