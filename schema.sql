-- BookMyShow schema
-- MySQL — run this first on a fresh database

CREATE TABLE `user` (
    user_id     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100)  NOT NULL,
    email       VARCHAR(150)  NOT NULL,
    phone       CHAR(10)      NOT NULL,
    created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_user_email (email),
    UNIQUE KEY uq_user_phone (phone)
);

CREATE TABLE theatre (
    theatre_id  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    name        VARCHAR(150)  NOT NULL,
    address     VARCHAR(255)  NOT NULL,
    city        VARCHAR(100)  NOT NULL,
    pincode     CHAR(6)       NOT NULL,
    PRIMARY KEY (theatre_id)
);

CREATE TABLE screen (
    screen_id    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    theatre_id   INT UNSIGNED  NOT NULL,
    screen_name  VARCHAR(50)   NOT NULL,
    screen_type  ENUM('2D','3D','IMAX','4DX') NOT NULL DEFAULT '2D',
    total_seats  SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (screen_id),
    FOREIGN KEY (theatre_id) REFERENCES theatre(theatre_id)
);

-- physical seats per screen; doesn't change show to show
CREATE TABLE seat (
    seat_id      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    screen_id    INT UNSIGNED  NOT NULL,
    row_label    CHAR(2)       NOT NULL,
    seat_number  SMALLINT      NOT NULL,
    seat_type    ENUM('REGULAR','PREMIUM','RECLINER') NOT NULL DEFAULT 'REGULAR',
    PRIMARY KEY (seat_id),
    UNIQUE KEY uq_seat_position (screen_id, row_label, seat_number),
    FOREIGN KEY (screen_id) REFERENCES screen(screen_id)
);

CREATE TABLE movie (
    movie_id          INT UNSIGNED       NOT NULL AUTO_INCREMENT,
    title             VARCHAR(200)       NOT NULL,
    language          VARCHAR(50)        NOT NULL,
    duration_minutes  SMALLINT UNSIGNED  NOT NULL,
    genre             VARCHAR(100)       NOT NULL,
    rating            ENUM('U','UA','A','S') NOT NULL,
    release_date      DATE               NOT NULL,
    poster_url        VARCHAR(512)       NOT NULL,
    PRIMARY KEY (movie_id)
);

CREATE TABLE `show` (
    show_id     INT UNSIGNED   NOT NULL AUTO_INCREMENT,
    movie_id    INT UNSIGNED   NOT NULL,
    screen_id   INT UNSIGNED   NOT NULL,
    show_date   DATE           NOT NULL,
    show_time   TIME           NOT NULL,
    base_price  DECIMAL(8,2)   NOT NULL,
    status      ENUM('SCHEDULED','CANCELLED','HOUSEFULL','COMPLETED') NOT NULL DEFAULT 'SCHEDULED',
    PRIMARY KEY (show_id),
    -- a screen can only have one show at any given date+time
    UNIQUE KEY uq_show_slot (screen_id, show_date, show_time),
    -- frequently filtered column; also covers the range query for next-7-days
    INDEX idx_show_date (show_date),
    CHECK (base_price > 0),
    FOREIGN KEY (movie_id)  REFERENCES movie(movie_id),
    FOREIGN KEY (screen_id) REFERENCES screen(screen_id)
);

CREATE TABLE booking (
    booking_id    INT UNSIGNED   NOT NULL AUTO_INCREMENT,
    user_id       INT UNSIGNED   NOT NULL,
    show_id       INT UNSIGNED   NOT NULL,
    booked_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(10,2)  NOT NULL,
    status        ENUM('CONFIRMED','CANCELLED','PENDING') NOT NULL DEFAULT 'PENDING',
    PRIMARY KEY (booking_id),
    CHECK (total_amount > 0),
    FOREIGN KEY (user_id) REFERENCES `user`(user_id),
    FOREIGN KEY (show_id) REFERENCES `show`(show_id)
);

-- show_id is included here (redundant with booking→show) so we can enforce
-- UNIQUE(show_id, seat_id) — prevents double-booking at the DB level
CREATE TABLE booking_seat (
    booking_seat_id  INT UNSIGNED   NOT NULL AUTO_INCREMENT,
    booking_id       INT UNSIGNED   NOT NULL,
    seat_id          INT UNSIGNED   NOT NULL,
    show_id          INT UNSIGNED   NOT NULL,
    price_paid       DECIMAL(8,2)   NOT NULL,
    PRIMARY KEY (booking_seat_id),
    CHECK (price_paid > 0),
    UNIQUE KEY uq_show_seat (show_id, seat_id),
    FOREIGN KEY (booking_id) REFERENCES booking(booking_id),
    FOREIGN KEY (seat_id)    REFERENCES seat(seat_id),
    FOREIGN KEY (show_id)    REFERENCES `show`(show_id)
);
