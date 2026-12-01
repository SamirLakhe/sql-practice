USE insurance;
-- DATASET:- https://www.kaggle.com/datasets/thedevastator/insurance-claim-analysis-demographic-and-health

-- Problem 1: What are the top 5 patients who claimed the highest insurance amounts?
SELECT *
FROM insurance_data
ORDER BY claim DESC
LIMIT 5;   

-- Problem 2: What is the average insurance claimed by patients based on the number of children they have?
SELECT DISTINCT children, AVG(claim) OVER(PARTITION BY children) AS avg_claim FROM insurance_data
WHERE claim > avg_claim;


-- Problem 3: What is the highest and lowest claimed amount by patients in each region?
SELECT DISTINCT 
    region, 
    MAX(claim) OVER(PARTITION BY region) AS max_claim, 
    MIN(claim) OVER(PARTITION BY region) AS min_claim  FROM insurance_data
WHERE region IS NOT NULL;


-- Problem 4: What is the percentage of smokers in each age group?


SELECT age, ((t2.smoker_count / t2.pep_count ) * 100) AS 'smoker_pct'
FROM (
    SELECT DISTINCT
        *,
        COUNT(*) OVER(partition by age, smoker) AS 'smoker_count'  
    FROM (SELECT age, smoker, COUNT(*) OVER(PARTITION BY age) AS 'pep_count' FROM insurance_data
                        WHERE age IS NOT NULL) t1
    WHERE smoker = 'Yes'
) t2;


-- Problem 5: What is the difference between the claimed amount of each patient and the first claimed amount of that patient?
SELECT 
    *,
    claim - FIRST_VALUE(claim) OVER() AS dif_first_claim
FROM insurance_data;


-- Problem 6: For each patient, calculate the difference between their claimed amount and the average claimed amount of patients with the same number of children.
SELECT 
    *,
    claim - AVG(claim) OVER(PARTITION BY children) AS diff_from_avg_claim
FROM insurance_data;



-- Problem 7: Show the patient with the highest BMI in each region and their respective rank.

SELECT 
    * 
    FROM (
        SELECT 
            PatientID,  
            bmi, 
            region,
            RANK() OVER(PARTITION BY region ORDER BY bmi DESC) AS bmi_rank
        FROM insurance_data
        WHERE region IS NOT NULL
        ) t1

WHERE bmi_rank = 1
;



-- Problem 8: Calculate the difference between the claimed amount of each patient and the claimed amount of the patient who has the highest BMI in their region.
SELECT
    PatientID,
    bmi,
    region,
    claim,
    claim - FIRST_VALUE(claim) OVER (
        PARTITION BY region
        ORDER BY bmi DESC
    ) AS highest_bmi_claim_diff
FROM insurance_data
WHERE region IS NOT NULL;


-- Problem 9: For each patient, calculate the difference in claim amount between the patient and the patient with the highest claim amount among patients with the 
-- same bmi and smoker status, within the same region. Return the result in descending order difference.

SELECT
    PatientID,
    MAX(claim) OVER(PARTITION BY bmi,smoker,region) - claim AS diff_claim
FROM insurance_data

ORDER BY diff_claim DESC;


-- Problem 10: For each patient, find the maximum BMI value among their next three records (ordered by age).
SELECT 
    *,
    MAX(mbmi) OVER(ROWS BETWEEN 0 PRECEDING AND 2 FOLLOWING) AS 'max_bmi'
FROM (
        SELECT 
            PatientID,
            age,
            bmi,
            LEAD(bmi) OVER(ORDER BY age) AS 'mbmi'
        FROM insurance_data
    ) t1;



-- Problem 11: For each patient, find the rolling average of the last 2 claims.
SELECT 
    PatientID,
    claim,
    AVG(claim) OVER(ORDER BY PatientID ROWS BETWEEN 1 PRECEDING AND CURRENT ROW ) AS 'avg_bmi'
FROM insurance_data;


-- Problem 12: Find the first claimed insurance value for male and female patients, within each region order the data by patient age in ascending order, 
-- and only include patients who are non-diabetic and have a bmi value between 25 and 30.
SELECT DISTINCT
    region,
    gender,
    FIRST_VALUE(claim) OVER(
        PARTITION BY 
            region,
            gender 
        ORDER BY age ASC) AS first_claim
FROM insurance_data
WHERE
    diabetic = 'No' AND 
    bmi BETWEEN 25 AND 30
    AND region IS NOT NULL




