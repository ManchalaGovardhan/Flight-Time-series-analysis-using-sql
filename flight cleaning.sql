USE practice;
-- time series data 
-- Q1. Find the month with the most number of flights.
SELECT MONTHNAME(Date_of_Journey) AS Month_Name, COUNT(*) AS Total_Flights
FROM flights
GROUP BY MONTH(Date_of_Journey), MONTHNAME(Date_of_Journey)
ORDER BY Total_Flights DESC LIMIT 1;
-- Q2. Which weekday has the most costly flights?
SELECT DAYNAME(Date_of_Journey) AS Weekday, AVG(Price) AS Avg_Price
FROM flights GROUP BY DAYNAME(Date_of_Journey)
ORDER BY Avg_Price DESC LIMIT 1;
-- Q3. Find the number of Indigo flights every month.
SELECT MONTHNAME(Date_of_Journey), COUNT(*) FROM flights
WHERE Airline = 'Indigo' GROUP BY MONTH(Date_of_Journey), MONTHNAME(Date_of_Journey)
ORDER BY MONTH(Date_of_Journey);
-- Q4. Find all flights departing between 10 AM and 2 PM from Delhi to Bangalore.
SELECT * FROM flights WHERE Source = 'Delhi' AND Destination = 'Banglore'
AND Dep_time BETWEEN '10:00:00' AND '14:00:00';
-- Q5. Find the number of flights departing on weekends from Bangalore.
SELECT COUNT(*) FROM flights WHERE Source = 'Banglore'
AND DAYOFWEEK(Date_of_Journey) IN (1, 7);
-- Q6. Calculate the arrival time by adding flight duration to departure time.
UPDATE flights SET departure = STR_TO_DATE(CONCAT(Date_of_Journey, ' ', Dep_time), '%Y-%m-%d %H:%i');
UPDATE flights SET arrival = DATE_ADD(departure, INTERVAL duration_mins MINUTE);
-- Q7. Find the number of flights that travel across multiple dates.
SELECT COUNT(*) FROM flights
WHERE DATE(departure) <> DATE(arrival);
-- Q8. Calculate the average duration of flights between all city pairs in Xh Ym format.
SELECT Source, Destination, TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins) * 60), '%kh %im') AS Avg_Duration
FROM flights GROUP BY Source, Destination;
-- Q9. Find flights departing before midnight and arriving after midnight with zero stops.
SELECT Airline FROM flights
WHERE TIME(Arrival) < TIME(Departure) AND Total_Stops = 'non-stop';
-- Q10. Find quarter-wise number of flights for each airline.
SELECT Airline, QUARTER(departure) AS Quarter, COUNT(*) AS Total_Flights
FROM flights GROUP BY Airline, QUARTER(departure);
-- Q11. Find average duration of flights having 1 stop vs more than 1 stop.
WITH t AS (SELECT *, CASE WHEN Total_Stops = '1 stop' THEN '1 stop' ELSE 'more stops' END AS Stop_Type FROM 
flights WHERE Total_Stops <> 'non-stop')
SELECT Stop_Type, TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins) * 60), '%kh %im') AS Avg_Duration FROM t GROUP BY Stop_Type;
-- Q12. Find all Air India flights between 1st March 2019 and 10th March 2019 originating from Delhi.
SELECT * FROM flights WHERE Airline = 'Air India' AND Source = 'Delhi' AND DATE(departure) BETWEEN '2019-03-01' AND '2019-03-10';
-- Q13. Find the longest flight of each airline.
SELECT Airline, TIME_FORMAT(SEC_TO_TIME(MAX(duration_mins) * 60), '%kh %im') AS Longest_Duration FROM flights GROUP BY Airline;
-- Q14. Find pairs of cities having an average flight duration greater than 3 hours.
SELECT Source, Destination, TIME_FORMAT(SEC_TO_TIME(AVG(duration_mins) * 60), '%kh %im') AS Avg_Duration
FROM flights GROUP BY Source, Destination HAVING AVG(duration_mins) > 180;
-- Q15. Make a weekday vs time grid showing flight frequency from Bangalore to Delhi.
SELECT DAYNAME(departure) AS Weekday,
SUM(CASE WHEN HOUR(departure) BETWEEN 0 AND 5 THEN 1 ELSE 0 END) AS '12AM-6AM',
SUM(CASE WHEN HOUR(departure) BETWEEN 6 AND 11 THEN 1 ELSE 0 END) AS '6AM-12PM',
SUM(CASE WHEN HOUR(departure) BETWEEN 12 AND 17 THEN 1 ELSE 0 END) AS '12PM-6PM',
SUM(CASE WHEN HOUR(departure) BETWEEN 18 AND 23 THEN 1 ELSE 0 END) AS '6PM-12AM'
FROM flights WHERE Source = 'Banglore' AND Destination = 'Delhi' GROUP BY DAYNAME(departure);
-- Q16. Make a weekday vs time grid showing average flight price from Bangalore to Delhi.
SELECT DAYNAME(departure) AS Weekday,
AVG(CASE WHEN HOUR(departure) BETWEEN 0 AND 5 THEN Price END) AS '12AM-6AM',
AVG(CASE WHEN HOUR(departure) BETWEEN 6 AND 11 THEN Price END) AS '6AM-12PM',
AVG(CASE WHEN HOUR(departure) BETWEEN 12 AND 17 THEN Price END) AS '12PM-6PM',
AVG(CASE WHEN HOUR(departure) BETWEEN 18 AND 23 THEN Price END) AS '6PM-12AM'
FROM flights WHERE Source = 'Banglore' AND Destination = 'Delhi' GROUP BY DAYNAME(departure);