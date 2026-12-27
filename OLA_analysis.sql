DROP TABLE IF EXISTS booking;

CREATE TABLE booking (
    booking_date DATE,
    booking_time TIME,
    booking_id VARCHAR(20) PRIMARY KEY,
    booking_status VARCHAR(30),
    customer_id VARCHAR(20),
    vehicle_type VARCHAR(30),
    pickup_location VARCHAR(100),
    drop_location VARCHAR(100),
    v_tat INT,              --Vehicle Turn Around Time
    c_tat INT,				--Customer Turn Around Time
    canceled_rides_by_customer VARCHAR(100),
    canceled_rides_by_driver VARCHAR(100),
    incomplete_rides VARCHAR(20),
    incomplete_rides_reason VARCHAR(255),
    booking_value DECIMAL(10,2),
    payment_method VARCHAR(30),
    ride_distance DECIMAL(8,2),
    driver_ratings DECIMAL(2,1),
    customer_rating DECIMAL(2,1)
);


select * from booking

select  v_tat, c_tat from booking

-- 1. Retrieve all successful bookings:
CREATE VIEW successful_booking AS
SELECT * from booking
where booking_status = 'Success';


SELECT * FROM successful_booking;

-- 2. Find the average ride distance for each vehicle type:

CREATE VIEW avg_ride_distance AS
SELECT 
	vehicle_type,avg( ride_distance) AS avg_distance FROM booking
	GROUP BY  vehicle_type;

SELECT * FROM avg_ride_distance


-- 3. Get the total number of cancelled rides by customers:
 	SELECT COUNT(canceled_rides_by_customer)  FROM booking;

 
-- 4. List the top 7 customers who booked the highest number of rides:
	SELECT 
			customer_id,COUNT(booking_id) as total_rides
	FROM booking
	 GROUP BY customer_id
	 ORDER BY total_rides desc
	 LIMIT 7;

-- 5. Get the number of rides cancelled by drivers due to Customer related issue:
   SELECT 
         COUNT(canceled_rides_by_driver)
    FROM booking
	where canceled_rides_by_driver = 'Customer related issue';



   
-- 6. Find the maximum and minimum driver ratings for 'Prime SUV' bookings:
  SELECT
  		MAX( driver_ratings) AS max_rating,
		MIN( driver_ratings) AS min_rating
	FROM booking
	WHERE  vehicle_type = 'Prime SUV'


SELECT DISTINCT(booking_status)
 FROM booking
	
-- 7. Retrieve all rides where payment was made using Cash:
     SELECT 
	        booking_id
	FROM booking
	WHERE payment_method = 'Cash';
	
-- 8. Find the average customer rating per vehicle type:
       SELECT 
	         vehicle_type,AVG(customer_rating) as AVG_cust_rating
	   FROM booking
	   GROUP BY vehicle_type
			 
-- 9. Calculate the total booking value of rides completed successfully:
      SELECT SUM(booking_value) AS total_successful_value
	  FROM booking
	  WHERE booking_status = 'Success';
 

	  
-- 10. List all incomplete rides along with the reason:


  SELECT booking_id,
       incomplete_rides_reason
FROM booking
WHERE incomplete_rides = 'Yes';


--11. Find top 5 Drop locations by total booking value
	SELECT
		  drop_location,SUM(booking_value) AS  total_booking_value
	 FROM booking
	 GROUP BY drop_location
	 ORDER BY total_booking_value DESC
	 LIMIT 5;

-- Count bookings for each hour and identify busiest hours

   SELECT
    EXTRACT(HOUR FROM booking_time) AS booking_hour,
    COUNT(*) AS total_bookings
FROM booking
GROUP BY booking_hour
ORDER BY total_bookings DESC
LIMIT 5;
  

--16. Find the percentage of rides cancelled by customers and drivers.

SELECT
    ROUND(
        100.0 * SUM(CASE WHEN canceled_rides_by_customer IS NOT NULL THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS customer_cancel_pct,
    ROUND(
        100.0 * SUM(CASE WHEN canceled_rides_by_driver IS NOT NULL THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS driver_cancel_pct
FROM booking;



--Which vehicle type provides the fastest overall service?
SELECT vehicle_type,
       ROUND(AVG(c_tat),2) AS avg_trip_time
FROM booking
GROUP BY vehicle_type
ORDER BY avg_trip_time;

-- what is the max, min, avg ride_distance
SELECT
	MAX(ride_distance) max_ride_distance,
	MIN(ride_distance) min_ride_distance,
	AVG(ride_distance) avg_ride_distance
FROM booking;




--Which vehicle type generates the highest revenue?
SELECT
    vehicle_type,
    SUM(booking_value) AS revenue
FROM booking
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY revenue DESC;