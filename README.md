# BookMyShow — DB Design

Simplified schema for a movie ticketing platform. A user picks a theatre, picks a date, sees all shows running that day, and books seats.

---

## Schema

8 tables. Create order matters because of foreign key constraints — run `schema.sql` first, then `sample_data.sql`.

```
theatre
  └── screen
        ├── seat
        └── show ──── movie
              └── booking_seat
                        └── booking
                              └── user
```

---

## Tables

### user

| Column | Type | Notes |
|--------|------|-------|
| user_id | INT UNSIGNED | PK |
| name | VARCHAR(100) | |
| email | VARCHAR(150) | unique |
| phone | CHAR(10) | unique |
| created_at | DATETIME | defaults to now |

| user_id | name | email | phone |
|---------|------|-------|-------|
| 1 | Siva prasad | siva.prasad@example.com | 9876543210 |
| 2 | Elangovan | elangovan@example.com | 9123456780 |

---

### theatre

| Column | Type |
|--------|------|
| theatre_id | INT UNSIGNED PK |
| name | VARCHAR(150) |
| address | VARCHAR(255) |
| city | VARCHAR(100) |
| pincode | CHAR(6) |

| theatre_id | name | address | city | pincode |
|------------|------|---------|------|---------|
| 1 | PVR Cinemas Phoenix | 142, Velachery Rd, Phoenix MarketCity | Chennai | 600042 |
| 2 | INOX Garuda Mall | 1, Magrath Rd, Ashok Nagar | Bengaluru | 560025 |

---

### screen

Each theatre has multiple screens. `screen_type` affects ticket pricing.

| Column | Type |
|--------|------|
| screen_id | INT UNSIGNED PK |
| theatre_id | INT UNSIGNED FK |
| screen_name | VARCHAR(50) |
| screen_type | ENUM('2D','3D','IMAX','4DX') |
| total_seats | SMALLINT UNSIGNED |

| screen_id | theatre_id | screen_name | screen_type | total_seats |
|-----------|------------|-------------|-------------|-------------|
| 1 | 1 | Screen 1 | IMAX | 6 |
| 2 | 1 | Screen 2 | 2D | 6 |
| 3 | 2 | Screen A | 3D | 6 |
| 4 | 2 | Screen B | 4DX | 6 |

---

### seat

Physical seats in a screen — these don't change per show. `(screen_id, row_label, seat_number)` has a unique constraint so you can't have duplicate positions.

| Column | Type |
|--------|------|
| seat_id | INT UNSIGNED PK |
| screen_id | INT UNSIGNED FK |
| row_label | CHAR(2) |
| seat_number | SMALLINT |
| seat_type | ENUM('REGULAR','PREMIUM','RECLINER') |

| seat_id | screen_id | row_label | seat_number | seat_type |
|---------|-----------|-----------|-------------|-----------|
| 1 | 1 | A | 1 | REGULAR |
| 2 | 1 | A | 2 | REGULAR |
| 4 | 1 | B | 1 | RECLINER |
| 7 | 2 | A | 1 | REGULAR |
| 10 | 2 | B | 1 | PREMIUM |

---

### movie

| Column | Type |
|--------|------|
| movie_id | INT UNSIGNED PK |
| title | VARCHAR(200) |
| language | VARCHAR(50) |
| duration_minutes | SMALLINT UNSIGNED |
| genre | VARCHAR(100) |
| rating | ENUM('U','UA','A','S') |
| release_date | DATE |
| poster_url | VARCHAR(512) |

| movie_id | title | language | duration_minutes | genre | rating | release_date |
|----------|-------|----------|-----------------|-------|--------|--------------|
| 1 | Kalki 2898 AD | Telugu | 181 | Sci-Fi/Action | UA | 2024-06-27 |
| 2 | Stree 2 | Hindi | 135 | Horror/Comedy | UA | 2024-08-15 |
| 3 | Kanguva | Tamil | 170 | Action/Fantasy | UA | 2024-11-14 |

---

### show

One row per screening — a movie playing on a specific screen at a specific date and time.

| Column | Type |
|--------|------|
| show_id | INT UNSIGNED PK |
| movie_id | INT UNSIGNED FK |
| screen_id | INT UNSIGNED FK |
| show_date | DATE |
| show_time | TIME |
| base_price | DECIMAL(8,2) CHECK > 0 |
| status | ENUM('SCHEDULED','CANCELLED','HOUSEFULL','COMPLETED') |

Unique constraint: `(screen_id, show_date, show_time)` — prevents scheduling two shows in the same screen at the same time.  
Index: `show_date` — speeds up the date-range queries for the next-7-days feature.

| show_id | movie_id | screen_id | show_date | show_time | base_price | status |
|---------|----------|-----------|-----------|-----------|------------|--------|
| 1 | 1 | 1 | 2026-04-19 | 10:00:00 | 450.00 | SCHEDULED |
| 2 | 2 | 2 | 2026-04-19 | 13:30:00 | 220.00 | SCHEDULED |
| 5 | 2 | 3 | 2026-04-19 | 10:30:00 | 300.00 | SCHEDULED |
| 6 | 3 | 4 | 2026-04-19 | 14:00:00 | 500.00 | HOUSEFULL |

---

### booking

`total_amount` is stored rather than computed so the booking history doesn't change if the show price is updated later.

| Column | Type |
|--------|------|
| booking_id | INT UNSIGNED PK |
| user_id | INT UNSIGNED FK |
| show_id | INT UNSIGNED FK |
| booked_at | DATETIME |
| total_amount | DECIMAL(10,2) |
| status | ENUM('CONFIRMED','CANCELLED','PENDING') |

| booking_id | user_id | show_id | booked_at | total_amount | status |
|------------|---------|---------|-----------|--------------|--------|
| 1 | 1 | 1 | 2026-04-19 09:00:00 | 900.00 | CONFIRMED |
| 2 | 2 | 5 | 2026-04-19 09:15:00 | 300.00 | CONFIRMED |

---

### booking_seat

Ties specific seats to a booking. `show_id` is included here so we can put a unique constraint on `(show_id, seat_id)` — that's what stops two people from booking the same seat for the same show at the DB level.

`price_paid` is per-seat because RECLINER/PREMIUM seats can cost more than REGULAR for the same show.

| Column | Type |
|--------|------|
| booking_seat_id | INT UNSIGNED PK |
| booking_id | INT UNSIGNED FK |
| seat_id | INT UNSIGNED FK |
| show_id | INT UNSIGNED FK |
| price_paid | DECIMAL(8,2) |

Unique constraint: `(show_id, seat_id)`

| booking_seat_id | booking_id | seat_id | show_id | price_paid |
|-----------------|------------|---------|---------|------------|
| 1 | 1 | 1 | 1 | 450.00 |
| 2 | 1 | 4 | 1 | 450.00 |
| 3 | 2 | 13 | 5 | 300.00 |

---

## Normalization

The schema is in BCNF. All PKs are single-column surrogates so there's no partial dependency possible. No non-key column depends on another non-key column (no transitive dependency). Natural candidate keys — email, phone, `(screen_id, row_label, seat_number)`, `(show_id, seat_id)` — all have unique constraints. The two stored aggregates (`total_amount`, `price_paid`) are intentional for financial record immutability, not normalization issues.

The `genre` column (`VARCHAR(100)`) stores a single atomic genre label (e.g., `'Horror/Comedy'` is the name of the genre, not two separate values). It is treated as one indivisible attribute, so atomicity is preserved and there is no 1NF violation.

---

## P1 — Schema

See [`schema.sql`](schema.sql).

`show` and `user` are backtick-quoted since they're reserved words in MySQL.

---

## P2 — Queries

See [`queries.sql`](queries.sql).

**Query 1 — shows at a theatre on a given date** (P2 requirement)

`@theatre_id` and `@show_date` are the two input parameters — set them before running.

```sql
SET @theatre_id = 1;            -- e.g. 1 = PVR Chennai
SET @show_date  = CURDATE();    -- e.g. '2026-04-23'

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
```

**Query 2 — available seats for a show**

```sql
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
```

**Query 3 — all shows at a theatre over the next 7 days**

Addresses the "users can view the next 7 days" requirement. Returns every active show from today through today + 6 days, ordered by date then time.

```sql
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
```

---

## Setup

```bash
mysql -u root -p -e "CREATE DATABASE bookmyshow;"
mysql -u root -p bookmyshow < schema.sql
mysql -u root -p bookmyshow < sample_data.sql
mysql -u root -p bookmyshow < queries.sql
```
