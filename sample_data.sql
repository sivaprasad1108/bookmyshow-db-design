-- Sample data — run after schema.sql
-- show dates use CURDATE() so they stay valid whenever this is run

INSERT INTO `user` (name, email, phone) VALUES
    ('Siva prasad', 'siva.prasad@example.com', '9876543210'),
    ('Elangovan',   'elangovan@example.com',   '9123456780');

INSERT INTO theatre (name, address, city, pincode) VALUES
    ('PVR Cinemas Phoenix', '142, Velachery Rd, Phoenix MarketCity, Velachery', 'Chennai',   '600042'),
    ('INOX Garuda Mall',    '1, Magrath Rd, Ashok Nagar',                       'Bengaluru', '560025');

-- 2 screens per theatre
INSERT INTO screen (theatre_id, screen_name, screen_type, total_seats) VALUES
    (1, 'Screen 1', 'IMAX', 6),
    (1, 'Screen 2', '2D',   6),
    (2, 'Screen A', '3D',   6),
    (2, 'Screen B', '4DX',  6);

-- 6 seats per screen: rows A (REGULAR) and B (premium tier varies by screen)
INSERT INTO seat (screen_id, row_label, seat_number, seat_type) VALUES
    (1, 'A', 1, 'REGULAR'),  (1, 'A', 2, 'REGULAR'),  (1, 'A', 3, 'REGULAR'),
    (1, 'B', 1, 'RECLINER'), (1, 'B', 2, 'RECLINER'), (1, 'B', 3, 'RECLINER'),

    (2, 'A', 1, 'REGULAR'),  (2, 'A', 2, 'REGULAR'),  (2, 'A', 3, 'REGULAR'),
    (2, 'B', 1, 'PREMIUM'),  (2, 'B', 2, 'PREMIUM'),  (2, 'B', 3, 'PREMIUM'),

    (3, 'A', 1, 'REGULAR'),  (3, 'A', 2, 'REGULAR'),  (3, 'A', 3, 'REGULAR'),
    (3, 'B', 1, 'PREMIUM'),  (3, 'B', 2, 'PREMIUM'),  (3, 'B', 3, 'PREMIUM'),

    (4, 'A', 1, 'REGULAR'),  (4, 'A', 2, 'REGULAR'),  (4, 'A', 3, 'REGULAR'),
    (4, 'B', 1, 'RECLINER'), (4, 'B', 2, 'RECLINER'), (4, 'B', 3, 'RECLINER');

INSERT INTO movie (title, language, duration_minutes, genre, rating, release_date, poster_url) VALUES
    ('Kalki 2898 AD', 'Telugu', 181, 'Sci-Fi/Action',  'UA', '2024-06-27', 'https://image.tmdb.org/t/p/original/4P3K5medethmTlsuN7UN5bmnATq.jpg'),
    ('Stree 2',       'Hindi',   135, 'Horror/Comedy',  'UA', '2024-08-15', 'https://image.tmdb.org/t/p/original/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg'),
    ('Kanguva',       'Tamil',   170, 'Action/Fantasy', 'UA', '2024-11-14', 'https://image.tmdb.org/t/p/original/kanguva_2024.jpg');

INSERT INTO `show` (movie_id, screen_id, show_date, show_time, base_price, status) VALUES
    -- PVR Chennai (screens 1 & 2)
    (1, 1, CURDATE(),                    '10:00:00', 450.00, 'SCHEDULED'),
    (2, 2, CURDATE(),                    '13:30:00', 220.00, 'SCHEDULED'),
    (3, 1, CURDATE() + INTERVAL 1 DAY,  '11:00:00', 400.00, 'SCHEDULED'),
    (1, 2, CURDATE() + INTERVAL 1 DAY,  '19:00:00', 250.00, 'SCHEDULED'),
    -- INOX Bengaluru (screens 3 & 4)
    (2, 3, CURDATE(),                    '10:30:00', 300.00, 'SCHEDULED'),
    (3, 4, CURDATE(),                    '14:00:00', 500.00, 'HOUSEFULL'),
    (1, 3, CURDATE() + INTERVAL 3 DAY,  '18:00:00', 320.00, 'SCHEDULED'),
    (2, 4, CURDATE() + INTERVAL 6 DAY,  '21:00:00', 480.00, 'SCHEDULED');

INSERT INTO booking (user_id, show_id, total_amount, status) VALUES
    (1, 1, 900.00, 'CONFIRMED'),
    (2, 5, 300.00, 'CONFIRMED');

-- booking 1: seats A1 (seat_id=1) + B1 (seat_id=4) for show 1
-- booking 2: seat A1 (seat_id=13) for show 5
INSERT INTO booking_seat (booking_id, seat_id, show_id, price_paid) VALUES
    (1, 1,  1, 450.00),
    (1, 4,  1, 450.00),
    (2, 13, 5, 300.00);
