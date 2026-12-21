 -- complete details of entry and exit
 
 WITH exit_details AS
 (SELECT t.card_id
       ,t.station_id AS entry_stat_id
       ,t.tap_type AS entry_type
       ,t.tap_time AS entry_time
       ,LEAD(t.station_id) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_stat_id
       ,LEAD(t.tap_type) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_type
       ,LEAD(t.tap_time) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_time
FROM taps t)

SELECT card_id
	,s1.name AS entry_station
      ,s2.name AS exit_station
      ,TIMESTAMPDIFF(MINUTE, entry_time, exit_time) AS duration_minutes
FROM exit_details e JOIN stations s1 ON e.entry_stat_id = s1.station_id
				   JOIN stations s2 ON e.exit_stat_id = s2.station_id
WHERE entry_type = 'IN' AND exit_type = 'OUT';



-- incomplete details

WITH exit_details AS
(SELECT t.card_id
       ,t.station_id AS entry_stat_id
       ,t.tap_type AS entry_type
       ,t.tap_time AS entry_time
       ,LEAD(t.station_id) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_stat_id
       ,LEAD(t.tap_type) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_type
       ,LEAD(t.tap_time) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_time
FROM taps t)

SELECT card_id
      ,entry_stat_id
      ,entry_time
      ,entry_type
      ,exit_type
FROM exit_details
WHERE entry_type = 'IN' AND (exit_type = 'IN' OR exit_type IS NULL);

-- peak hour

WITH tap_details AS 
(SELECT card_id
	   ,tap_type
	   ,tap_time
       ,LEAD(tap_type) OVER (PARTITION BY card_id ORDER BY tap_time) AS next_tap_type
FROM taps
),
journeys AS 
(SELECT tap_time AS entry_time
        ,CASE
            WHEN TIME(tap_time) BETWEEN '07:00:00' AND '09:59:59' THEN 'PEAK_AM'
            WHEN TIME(tap_time) BETWEEN '17:00:00' AND '19:59:59' THEN 'PEAK_PM'
            ELSE 'OFF_PEAK'
        END AS time_band
FROM tap_details
WHERE tap_type = 'IN' AND next_tap_type = 'OUT'
)

SELECT time_band
      ,COUNT(*) AS total_journeys
FROM journeys
GROUP BY time_band;

-- fare calculation

WITH exit_details AS
(SELECT t.card_id
      ,t.station_id AS entry_stat_id
      ,t.tap_type AS entry_type
      ,t.tap_time AS entry_time
      ,LEAD(t.station_id) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_stat_id
      ,LEAD(t.tap_type) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_type
      ,LEAD(t.tap_time) OVER (PARTITION BY t.card_id ORDER BY t.tap_time) AS exit_time
FROM taps t
)

SELECT e.card_id,
      ,c.holder_type,
      ,s1.name AS entry_station
      ,s2.name AS exit_station
      ,TIMESTAMPDIFF(MINUTE,e.entry_time,e.exit_time) AS duration
      ,ABS(s1.zone - s2.zone) AS zones
      ,CASE
          WHEN c.holder_type IN ('STUDENT', 'SENIOR') THEN (10 + 5 * ABS(s1.zone - s2.zone)) * 0.50
          ELSE (10 + 5 * ABS(s1.zone - s2.zone))
      END + CASE
               WHEN TIMESTAMPDIFF(MINUTE,e.entry_time,e.exit_time) > 90 THEN 20
            ELSE 0
            END 
      AS final_fare
FROM exit_details e JOIN cards c ON e.card_id = c.card_id
                    JOIN stations s1 ON e.entry_stat_id = s1.station_id
                    JOIN stations s2 ON e.exit_stat_id = s2.station_id
WHERE e.entry_type = 'IN' AND e.exit_type = 'OUT';

DELIMITER $$
CREATE PROCEDURE sp_tap_out(
      IN p_card_id INT,
      IN p_station_id INT,
      IN p_tap_time DATETIME
)
BEGIN
      