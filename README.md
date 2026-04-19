# BookMyShow — Database Design

## Problem Statement

Design a simplified relational database for a movie ticketing platform like BookMyShow.

**Core use cases:**
- For a given theatre, users can view all shows in the next 7 days
- For a selected date, users can see all movies and their show timings
- Users can book specific seats for a show

---

## Entity-Relationship Overview

```
user
 └── booking ──────────────────────────┐
                                        │
theatre                                 │
 └── screen ──── seat                  │
         └── show ◄────────── booking_seat
                  └── movie
```

**Relationships:**
- A `theatre` has many `screen`s
- A `screen` has many `seat`s (physical; show-independent)
- A `screen` hosts many `show`s
- A `show` schedules one `movie` on one `screen` at a specific date + time
- A `user` makes many `booking`s
- A `booking` is for one `show` by one `user`
- A `booking_seat` links a `booking` to specific `seat`s (and enforces no double-booking)

---

## Tables & Attributes

### 1. `user`

Stores registered users of the platform.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| user_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique user identifier |
| name | VARCHAR(100) | NOT NULL | Full name |
| email | VARCHAR(150) | NOT NULL, UNIQUE | Login identifier; used for confirmations |
| phone | CHAR(10) | NOT NULL, UNIQUE | Mobile number; used for OTP login |
| created_at | DATETIME | NOT NULL, DEFAULT NOW() | Account creation timestamp |

**Example rows:**

| user_id | name | email | phone | created_at |
|---------|------|-------|-------|------------|
| 1 | Arjun Sharma | arjun.sharma@example.com | 9876543210 | 2026-04-19 10:00:00 |
| 2 | Priya Nair | priya.nair@example.com | 9123456780 | 2026-04-19 11:30:00 |

---

### 2. `theatre`

A physical cinema venue.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| theatre_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique theatre identifier |
| name | VARCHAR(150) | NOT NULL | Theatre brand + location name |
| address | VARCHAR(255) | NOT NULL | Street address for navigation |
| city | VARCHAR(100) | NOT NULL | City (used for geo-filtering) |
| pincode | CHAR(6) | NOT NULL | Postal code |

**Example rows:**

| theatre_id | name | address | city | pincode |
|------------|------|---------|------|---------|
| 1 | PVR Cinemas Phoenix | 142, Velachery Rd, Phoenix MarketCity | Chennai | 600042 |
| 2 | INOX Garuda Mall | 1, Magrath Rd, Ashok Nagar | Bengaluru | 560025 |

---

### 3. `screen`

An auditorium inside a theatre.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| screen_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique screen identifier |
| theatre_id | INT UNSIGNED | NOT NULL, FK → theatre | Parent theatre |
| screen_name | VARCHAR(50) | NOT NULL | Display name (e.g., "Screen 1") |
| screen_type | ENUM | NOT NULL | 2D / 3D / IMAX / 4DX — drives pricing |
| total_seats | SMALLINT UNSIGNED | NOT NULL | Capacity; caps bookings per show |

**Example rows:**

| screen_id | theatre_id | screen_name | screen_type | total_seats |
|-----------|------------|-------------|-------------|-------------|
| 1 | 1 | Screen 1 | IMAX | 6 |
| 2 | 1 | Screen 2 | 2D | 6 |
| 3 | 2 | Screen A | 3D | 6 |
| 4 | 2 | Screen B | 4DX | 6 |

---

### 4. `seat`

Individual physical seat inside a screen. Rows are screen-level records (not per show).

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| seat_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique seat identifier |
| screen_id | INT UNSIGNED | NOT NULL, FK → screen | The screen this seat belongs to |
| row_label | CHAR(2) | NOT NULL | Row identifier (A, B, AA, …) |
| seat_number | SMALLINT | NOT NULL | Seat number within the row |
| seat_type | ENUM | NOT NULL | REGULAR / PREMIUM / RECLINER |
| — | — | UNIQUE(screen_id, row_label, seat_number) | No duplicate positions in a screen |

**Example rows:**

| seat_id | screen_id | row_label | seat_number | seat_type |
|---------|-----------|-----------|-------------|-----------|
| 1 | 1 | A | 1 | REGULAR |
| 2 | 1 | A | 2 | REGULAR |
| 4 | 1 | B | 1 | RECLINER |
| 7 | 2 | A | 1 | REGULAR |
| 10 | 2 | B | 1 | PREMIUM |

---

### 5. `movie`

A film title with its metadata.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| movie_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique movie identifier |
| title | VARCHAR(200) | NOT NULL | Film title |
| language | VARCHAR(50) | NOT NULL | Language of the print |
| duration_minutes | SMALLINT UNSIGNED | NOT NULL | Runtime |
| genre | VARCHAR(100) | NOT NULL | Genre(s) — used for browse/filter |
| rating | ENUM | NOT NULL | CBFC certificate: U / UA / A / S |
| release_date | DATE | NOT NULL | Theatrical release date |
| poster_url | VARCHAR(512) | NOT NULL | URL to movie poster image |

**Example rows:**

| movie_id | title | language | duration_minutes | genre | rating | release_date |
|----------|-------|----------|------------------|-------|--------|--------------|
| 1 | Kalki 2898 AD | Telugu | 181 | Sci-Fi/Action | UA | 2024-06-27 |
| 2 | Stree 2 | Hindi | 135 | Horror/Comedy | UA | 2024-08-15 |
| 3 | Kanguva | Tamil | 170 | Action/Fantasy | UA | 2024-11-14 |

---

### 6. `show`

A scheduled screening of a movie on a specific screen, date, and time.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| show_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique show identifier |
| movie_id | INT UNSIGNED | NOT NULL, FK → movie | Film being screened |
| screen_id | INT UNSIGNED | NOT NULL, FK → screen | Auditorium hosting the show |
| show_date | DATE | NOT NULL | Calendar date of the show |
| show_time | TIME | NOT NULL | Start time |
| base_price | DECIMAL(8,2) | NOT NULL | Base ticket price for this show |
| status | ENUM | NOT NULL | SCHEDULED / CANCELLED / HOUSEFULL / COMPLETED |

**Example rows:**

| show_id | movie_id | screen_id | show_date | show_time | base_price | status |
|---------|----------|-----------|-----------|-----------|------------|--------|
| 1 | 1 | 1 | 2026-04-19 | 10:00:00 | 450.00 | SCHEDULED |
| 2 | 2 | 2 | 2026-04-19 | 13:30:00 | 220.00 | SCHEDULED |
| 5 | 2 | 3 | 2026-04-19 | 10:30:00 | 300.00 | SCHEDULED |
| 6 | 3 | 4 | 2026-04-19 | 14:00:00 | 500.00 | HOUSEFULL |

---

### 7. `booking`

A reservation made by a user for one or more seats at a show.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| booking_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique booking identifier |
| user_id | INT UNSIGNED | NOT NULL, FK → user | The user who booked |
| show_id | INT UNSIGNED | NOT NULL, FK → show | The show being booked |
| booked_at | DATETIME | NOT NULL, DEFAULT NOW() | Booking timestamp |
| total_amount | DECIMAL(10,2) | NOT NULL | Total charged (stored, not derived) |
| status | ENUM | NOT NULL | CONFIRMED / CANCELLED / PENDING |

> `total_amount` is stored rather than derived so historical bookings are unaffected by future price changes.

**Example rows:**

| booking_id | user_id | show_id | booked_at | total_amount | status |
|------------|---------|---------|-----------|--------------|--------|
| 1 | 1 | 1 | 2026-04-19 09:00:00 | 900.00 | CONFIRMED |
| 2 | 2 | 5 | 2026-04-19 09:15:00 | 300.00 | CONFIRMED |

---

### 8. `booking_seat`

Maps a booking to specific seats. The `UNIQUE(show_id, seat_id)` constraint prevents double-booking at the database level.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| booking_seat_id | INT UNSIGNED | PK, AUTO_INCREMENT | Unique record identifier |
| booking_id | INT UNSIGNED | NOT NULL, FK → booking | Parent booking |
| seat_id | INT UNSIGNED | NOT NULL, FK → seat | The specific seat reserved |
| show_id | INT UNSIGNED | NOT NULL, FK → show | Denormalized for UNIQUE constraint |
| price_paid | DECIMAL(8,2) | NOT NULL | Per-seat price at time of booking |
| — | — | UNIQUE(show_id, seat_id) | DB-enforced double-booking prevention |

**Example rows:**

| booking_seat_id | booking_id | seat_id | show_id | price_paid |
|-----------------|------------|---------|---------|------------|
| 1 | 1 | 1 | 1 | 450.00 |
| 2 | 1 | 4 | 1 | 450.00 |
| 3 | 2 | 13 | 5 | 300.00 |

---

## Normalization

| Normal Form | How this schema satisfies it |
|-------------|------------------------------|
| **1NF** | All columns are atomic; no repeating groups or arrays |
| **2NF** | Every non-key column depends on the whole primary key (all PKs are single-column surrogate keys, so no partial dependency is possible) |
| **3NF** | No transitive dependencies — no non-key column is derived from another non-key column |
| **BCNF** | Every determinant is a candidate key; `UNIQUE` constraints on natural keys (email, phone, seat position, show+seat) are all candidate keys in their tables |

> `total_amount` in `booking` and `price_paid` in `booking_seat` are intentional denormalizations for financial immutability, not violations of normalization.

---

## P1 — Schema SQL

See [`schema.sql`](schema.sql) for the full CREATE TABLE statements.

```sql
-- Condensed view of the 8 tables (see schema.sql for full DDL):
-- user, theatre, screen, seat, movie, `show`, booking, booking_seat
```

Key design decisions:
- `show` and `user` are backtick-quoted because they are MySQL reserved words
- All foreign keys use `INT UNSIGNED` for consistency
- `UNIQUE KEY uq_show_seat (show_id, seat_id)` in `booking_seat` is the anti-double-booking lock

---

## P2 — Query SQL

See [`queries.sql`](queries.sql) for the full queries.

### Query 1 — All active shows at a theatre on a given date

```sql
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
  AND s.show_date  = CURDATE()      -- replace with desired date
  AND s.status NOT IN ('CANCELLED', 'COMPLETED')
ORDER BY s.show_time;
```

### Query 2 (Bonus) — Available seats for a specific show

```sql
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
      WHERE bs.show_id = 1
  )
ORDER BY s.row_label, s.seat_number;
```

---

## How to Run

```bash
# 1. Create the database
mysql -u root -p -e "CREATE DATABASE bookmyshow CHARACTER SET utf8mb4;"

# 2. Create all tables
mysql -u root -p bookmyshow < schema.sql

# 3. Load sample data
mysql -u root -p bookmyshow < sample_data.sql

# 4. Run queries
mysql -u root -p bookmyshow < queries.sql
```

To test with specific values, open `queries.sql`, replace `theatre_id` and `show_date` / `show_id` with values from the sample data, and re-run.
