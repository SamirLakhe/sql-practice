
-- DATASET:- https://www.kaggle.com/datasets/thedevastator/insurance-claim-analysis-demographic-and-health

-- Problem 7
-- How many patients have claimed more than the average claim amount for patients who are smokers and have at least one child, and belong to the southeast region?

SELECT COUNT(*) FROM insurance_data
WHERE claim > (SELECT AVG(claim) FROM insurance_data
              WHERE smoker = 'Yes'
              AND children > 0 
              AND region = 'southeast');



-- Problem 8
-- How many patients have claimed more than the average claim amount for patients who are not smokers and have a BMI greater than the average BMI for patients who have at least one child?

SELECT COUNT(claim) FROM insurance_data
WHERE claim > (SELECT AVG(claim) FROM insurance_data
              WHERE smoker = 'No'
              AND bmi > (SELECT AVG(bmi) FROM insurance_data
                        WHERE children > 0));



-- Problem 9
-- How many patients have claimed more than the average claim amount for patients who have a BMI greater than the average BMI for patients who are diabetic, have at least one child, and are from the southwest region?


SELECT COUNT(*) FROM insurance_data WHERE
claim > (SELECT AVG(claim) FROM insurance_data
        WHERE bmi > (SELECT AVG(bmi) FROM insurance_data
                      WHERE diabetic = 'Yes'
                      AND children > 0 
                      AND region = 'southwest'));


    
-- Problem 10:
-- What is the difference in the average claim amount between patients who are smokers and patients who are non-smokers, 
-- and have the same BMI and number of children?

WITH p10 AS (SELECT t1.smoker,ROUND(AVG(t1.claim),2) AS 'avg_claim' FROM insurance_data t1
JOIN insurance_data t2
ON t1.bmi = t2.bmi AND t1.children = t2.children AND t1.PatientID <> t2.PatientID
WHERE t1.smoker <> t2.smoker
GROUP BY t1.smoker)
SELECT MAX(avg_claim) - MIN(avg_claim) AS 'diff_claim_avg_amt' FROM p10;


