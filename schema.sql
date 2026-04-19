-- ============================================================
-- BookMyShow DB Design — P1: Schema (MySQL)
-- Run order: execute this file first on a fresh database
-- ============================================================

-- ---------------------------------------------------------------
-- Table: user
-- Stores registered users of the platform
-- ---------------------------------------------------------------
CREATE TABLE `user` (
    user_id     INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100)    NOT NULL,
    email       VARCHAR(150)    NOT NULL,
    phone       CHAR(10)        NOT NULL,
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_user_email (email),
    UNIQUE KEY uq_user_phone (phone)
);

-- ---------------------------------------------------------------
-- Table: theatre
-- A physical cinema venue
-- ---------------------------------------------------------------
CREATE TABLE theatre (
    theatre_id  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    name        VARCHAR(150)    NOT NULL,
    address     VARCHAR(255)    NOT NULL,
    city        VARCHAR(100)    NOT NULL,
    pincode     CHAR(6)         NOT NULL,
    PRIMARY KEY (theatre_id)
);

-- ---------------------------------------------------------------
-- Table: screen
-- An auditorium inside a theatre
-- ---------------------------------------------------------------
CREATE TABLE screen (
    screen_id    INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    theatre_id   INT UNSIGNED    NOT NULL,
    screen_name  VARCHAR(50)     NOT NULL,
    screen_type  ENUM('2D','3D','IMAX','4DX') NOT NULL DEFAULT '2D',
    total_seats  SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (screen_id),
    FOREIGN KEY (theatre_id) REFERENCES theatre(theatre_id)
);

-- ---------------------------------------------------------------
-- Table: seat
-- Individual seat inside a screen (physical, show-independent)
-- UNIQUE on (screen_id, row_label, seat_number) prevents
-- duplicate seat positions within a screen
-- ---------------------------------------------------------------
CREATE TABLE seat (
    seat_id      INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    screen_id    INT UNSIGNED    NOT NULL,
    row_label    CHAR(2)         NOT NULL,
    seat_number  SMALLINT        NOT NULL,
    seat_type    ENUM('REGULAR','PREMIUM','RECLINER') NOT NULL DEFAULT 'REGULAR',
    PRIMARY KEY (seat_id),
    UNIQUE KEY uq_seat_position (screen_id, row_label, seat_number),
    FOREIGN KEY (screen_id) REFERENCES screen(screen_id)
);

-- ---------------------------------------------------------------
-- Table: movie
-- A film title with its metadata
-- ---------------------------------------------------------------
CREATE TABLE movie (
    movie_id          INT UNSIGNED        NOT NULL AUTO_INCREMENT,
    title             VARCHAR(200)        NOT NULL,
    language          VARCHAR(50)         NOT NULL,
    duration_minutes  SMALLINT UNSIGNED   NOT NULL,
    genre             VARCHAR(100)        NOT NULL,
    rating            ENUM('U','UA','A','S') NOT NULL,
    release_date      DATE                NOT NULL,
    poster_url        VARCHAR(512)        NOT NULL,
    PRIMARY KEY (movie_id)
);

-- ---------------------------------------------------------------
-- Table: show
-- A scheduled screening of a movie on a specific screen,
-- date, and time
-- ---------------------------------------------------------------
CREATE TABLE `show` (
    show_id     INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    movie_id    INT UNSIGNED    NOT NULL,
    screen_id   INT UNSIGNED    NOT NULL,
    show_date   DATE            NOT NULL,
    show_time   TIME            NOT NULL,
    base_price  DECIMAL(8,2)    NOT NULL,
    status      ENUM('SCHEDULED','CANCELLED','HOUSEFULL','COMPLETED') NOT NULL DEFAULT 'SCHEDULED',
    PRIMARY KEY (show_id),
    FOREIGN KEY (movie_id)  REFERENCES movie(movie_id),
    FOREIGN KEY (screen_id) REFERENCES screen(screen_id)
);

-- ---------------------------------------------------------------
-- Table: booking
-- A reservation made by a user for a specific show
-- total_amount is stored (not derived) to preserve historical
-- pricing even if base_price changes later
-- ---------------------------------------------------------------
CREATE TABLE booking (
    booking_id    INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    user_id       INT UNSIGNED    NOT NULL,
    show_id       INT UNSIGNED    NOT NULL,
    booked_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(10,2)   NOT NULL,
    status        ENUM('CONFIRMED','CANCELLED','PENDING') NOT NULL DEFAULT 'PENDING',
    PRIMARY KEY (booking_id),
    FOREIGN KEY (user_id) REFERENCES `user`(user_id),
    FOREIGN KEY (show_id) REFERENCES `show`(show_id)
);

-- ---------------------------------------------------------------
-- Table: booking_seat
-- Maps specific seats to a booking for a given show.
-- UNIQUE on (show_id, seat_id) is the DB-level guard against
-- double-booking — two users cannot book the same seat for
-- the same show regardless of application-level logic.
-- price_paid is stored per seat because PREMIUM/RECLINER seats
-- cost more than REGULAR for the same show.
-- ---------------------------------------------------------------
CREATE TABLE booking_seat (
    booking_seat_id  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    booking_id       INT UNSIGNED    NOT NULL,
    seat_id          INT UNSIGNED    NOT NULL,
    show_id          INT UNSIGNED    NOT NULL,
    price_paid       DECIMAL(8,2)    NOT NULL,
    PRIMARY KEY (booking_seat_id),
    UNIQUE KEY uq_show_seat (show_id, seat_id),
    FOREIGN KEY (booking_id) REFERENCES booking(booking_id),
    FOREIGN KEY (seat_id)    REFERENCES seat(seat_id),
    FOREIGN KEY (show_id)    REFERENCES `show`(show_id)
);
