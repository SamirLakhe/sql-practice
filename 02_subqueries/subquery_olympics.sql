-- DATASET: https://www.kaggle.com/datasets/heesoo37/120-years-of-olympic-history-athletes-and-results


-- Problem 1
-- Display the names of athletes who won a gold medal in the 2008 Olympics and whose height is greater than the average height of all athletes in the 2008 Olympics.
SELECT * FROM athlete_events 
WHERE Height > (SELECT ROUND(AVG(Height), 2) FROM athlete_events
                WHERE Year = 2008) AND Medal = 'Gold' AND YEAR = 2008;



-- Problem 2
-- Display the names of athletes who won a medal in the sport of basketball in the 2016
-- Olympics and whose weight is less than the average weight of all athletes who won a medal in the 2016 Olympics.

SELECT Name FROM athlete_events 
WHERE 
    Medal IS NOT NULL 
    AND YEAR = 2016 
    AND Sport = 'Basketball'
    AND Weight < (SELECT AVG(Weight) FROM athlete_events
                WHERE Year = 2016 AND Sport = 'Basketball' AND Medal IS NOT NULL);


-- Problem 3
-- Display the names of all athletes who have won a medal in the sport of swimming in both the 2008 and 2016 Olympics.

SELECT DISTINCT ID, Name FROM athlete_events
WHERE ID IN (SELECT DISTINCT ID FROM athlete_events 
            WHERE ID IN (SELECT DISTINCT ID FROM athlete_events
                        WHERE Year = 2008  AND Sport = 'Swimming' AND Medal IS NOT NULL)
            AND Year = 2016 AND Sport = 'Swimming' AND Medal IS NOT NULL) ;

-- Problem 4
-- Display the names of all countries that have won more than 50 medals in a single year.

SELECT t2.Year, t1.region, t2.nMedal FROM noc_regions t1
JOIN (SELECT t1.Year, t1.NOC, COUNT(*) AS `nMedal` FROM athlete_events t1
    WHERE Medal is NOT NULL 
    GROUP BY t1.Year, t1.NOC
    HAVING nMedal > 50) t2
ON t1.NOC = t2.NOC;


-- Problem 5
-- Display the names of all athletes who have won medals in more than one sport in the same year.

SELECT DISTINCT Name FROM athlete_events 
WHERE ID IN
            (SELECT DISTINCT ID FROM athlete_events
            WHERE Medal IS NOT NULL
            GROUP BY Year,ID
            HAVING COUNT(DISTINCT(Sport)) > 1);


-- Problem 6
-- What is the average weight difference between male and female athletes in the Olympics who have won a medal in the same event?



WITH dif_wt AS (SELECT Sex, AVG(Weight) as 'avg_wt' FROM athlete_events
WHERE Medal IS NOT NULL 
AND Event IN (SELECT DISTINCT B.Event FROM (SELECT * FROM athlete_events
            WHERE Medal IS NOT NULL) A
            JOIN
            (SELECT * FROM athlete_events
            WHERE Medal IS NOT NULL) B
            ON A.Event = B.Event
            AND A.Sex <> B.Sex)
GROUP BY Sex
)
SELECT MAX(avg_wt) - MIN(avg_wt) AS 'avg_diff_Wt' FROM dif_wt;


