CREATE DATABASE publicdb;

USE publicdb;

CREATE TABLE stations(
         station_id INT PRIMARY KEY,
         name VARCHAR(30),
         line VARCHAR(10),
         zone INT CHECK (zone BETWEEN 1 AND 3));
         
INSERT INTO stations VALUES 
(1, 'Airport', 'BLUE', 3),
(2, 'Guindy', 'BLUE', 2),
(3, 'Teynampet', 'BLUE', 1),
(4, 'Central', 'GREEN', 1),
(5, 'Koyambedu', 'GREEN', 2),
(6, 'St Thomas Mount', 'GREEN', 3);
         
CREATE TABLE cards(
        card_id INT PRIMARY KEY,
        holder_type VARCHAR(10),
        balance DECIMAL(5,2) CHECK(balance >= 0));
        
INSERT INTO cards VALUES
(101, 'ADULT', 250),
(102, 'STUDENT', 80),
(103, 'ADULT', 12),
(104, 'SENIOR', 500);

CREATE TABLE taps(
    tap_id INT PRIMARY KEY,
    card_id INT,
    station_id INT,
    tap_type VARCHAR(10) CHECK(tap_type IN ('IN','OUT')),
    tap_time DATETIME,
    FOREIGN KEY (card_id) REFERENCES cards(card_id),
    FOREIGN KEY (station_id) REFERENCES stations(station_id),
    UNIQUE (card_id, tap_time)
);

INSERT INTO taps VALUES
(1, 101, 1, 'IN', '2026-12-15 08:02:00'),
(2, 101, 4, 'OUT', '2026-12-15 08:40:00'),
(3, 102, 5, 'IN', '2026-12-15 08:15:00'),
(4, 102, 3, 'OUT', '2026-12-15 08:41:00'),
(5, 103, 2, 'IN', '2026-12-15 09:00:00'),
(6, 103, 2, 'IN', '2026-12-15 09:07:00'),
(7, 103, 6, 'OUT', '2026-12-15 09:35:00'),
(8, 104, 3, 'IN', '2026-12-15 11:20:00'),
(9, 104, 4, 'OUT', '2026-12-15 13:05:00'),
(10, 101, 4, 'IN', '2026-12-15 18:10:00'),
(11, 101, 1, 'OUT', '2026-12-15 18:52:00'),
(12, 102, 3, 'IN', '2026-12-15 17:05:00'),
(13, 102, 5, 'OUT', '2026-12-15 17:30:00'),
(14, 101, 2, 'IN', '2026-12-16 07:55:00');