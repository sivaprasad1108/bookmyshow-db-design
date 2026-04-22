# BookMyShow DB Design Assignment

## Problem Statement

Design a simplified database for a movie ticketing platform like BookMyShow.

For a given theatre:
- Users can view the next 7 days
- For a selected date, users can see all movies and their show timings

---

## Submission Contents

This repository contains:
- Database schema design (normalized up to BCNF) — 8 tables
- Sample data for testing
- SQL queries to fetch shows by theatre and date

---

## Entities and Tables

### Core entities (directly required by the brief)

#### Theatre
- theatre_id (Primary Key)
- name
- address
- city
- pincode

#### Screen
- screen_id (Primary Key)
- theatre_id (Foreign Key → Theatre)
- screen_name
- screen_type (ENUM: 2D / 3D / IMAX / 4DX)
- total_seats

#### Movie
- movie_id (Primary Key)
- title
- language
- duration_minutes
- genre
- rating (ENUM: U / UA / A / S)
- release_date
- poster_url

#### Show
- show_id (Primary Key)
- movie_id (Foreign Key → Movie)
- screen_id (Foreign Key → Screen)
- show_date
- show_time
- base_price
- status (ENUM: SCHEDULED / CANCELLED / HOUSEFULL / COMPLETED)

### Extended entities (full ticketing flow)

#### User
- user_id (Primary Key)
- name
- email (unique)
- phone (unique)
- created_at

#### Seat
- seat_id (Primary Key)
- screen_id (Foreign Key → Screen)
- row_label
- seat_number
- seat_type (ENUM: REGULAR / PREMIUM / RECLINER)

#### Booking
- booking_id (Primary Key)
- user_id (Foreign Key → User)
- show_id (Foreign Key → Show)
- booked_at
- total_amount
- status (ENUM: CONFIRMED / CANCELLED / PENDING)

#### Booking Seat
- booking_seat_id (Primary Key)
- booking_id (Foreign Key → Booking)
- seat_id (Foreign Key → Seat)
- show_id (Foreign Key → Show)
- price_paid

---

## Relationships

- A Theatre has multiple Screens
- A Screen belongs to one Theatre
- A Screen has multiple Seats (physical, fixed per screen)
- A Movie can have multiple Shows
- A Show is scheduled for one Movie on one Screen at a specific date and time
- A User can make multiple Bookings
- A Booking covers one or more Seats for a specific Show

---

## Normalization

- **1NF**: All fields are atomic; no repeating groups
- **2NF**: No partial dependency; all non-key attributes depend on the full primary key
- **3NF**: No transitive dependency; non-key attributes depend only on the primary key
- **BCNF**: All determinants are candidate keys

---

## Table Creation (P1)

Refer to `schema.sql` for CREATE TABLE statements.

---

## Sample Data

Refer to `sample_data.sql` for INSERT statements.
Sample data covers shows spread across the next 7 days (CURDATE() through CURDATE() + 6) at two theatres.

---

## Queries (P2)

Refer to `queries.sql`.

**Query 1 — P2 requirement**: Fetches all active shows at a **given theatre** on a **given date**,
including movie title, language, show time, screen name, and screen type.
Input parameters: `@theatre_id`, `@show_date`.

**Query 3 — "next 7 days" requirement**: Fetches all active shows at a given theatre
across the next 7 dates so the front end can populate the date-picker and show listing.
Input parameter: `@theatre_id`.
