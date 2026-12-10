
-- =============================================
-- PROJECT: Student Academic Performance Analysis
-- DATABASE: student_performance_db
-- TABLE: students_performance
-- TOOL: MySQL Workbench
-- =============================================


-- Student Academic Performance Analysis
-- MySQL 8.0 (window functions and CTEs need 8.0 or later), run in MySQL Workbench
-- Table: students_performance


-- 1. Database Setup

CREATE DATABASE IF NOT EXISTS student_performance_db;

USE student_performance_db;


-- 2. Initial Data Exploration

-- Total number of imported student records
SELECT COUNT(*) AS total_students
FROM students_performance;

-- First 10 records
SELECT *
FROM students_performance
LIMIT 10;

-- Structure of the imported table
DESCRIBE students_performance;

-- Gender and the three subject scores
SELECT
    gender,
    `math score`,
    `reading score`,
    `writing score`
FROM students_performance;

-- Unique categories in each categorical column
SELECT DISTINCT
    gender
FROM students_performance
ORDER BY gender;

SELECT DISTINCT
    `parental level of education`
FROM students_performance
ORDER BY `parental level of education`;

SELECT DISTINCT
    lunch
FROM students_performance
ORDER BY lunch;

SELECT DISTINCT
    `test preparation course`
FROM students_performance
ORDER BY `test preparation course`;


-- 3. Data Quality Checks

-- Missing values in the score and gender columns
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS missing_gender,
    SUM(CASE WHEN `math score` IS NULL THEN 1 ELSE 0 END) AS missing_math_score,
    SUM(CASE WHEN `reading score` IS NULL THEN 1 ELSE 0 END) AS missing_reading_score,
    SUM(CASE WHEN `writing score` IS NULL THEN 1 ELSE 0 END) AS missing_writing_score,
    SUM(CASE WHEN `total_score` IS NULL THEN 1 ELSE 0 END) AS missing_total_score,
    SUM(CASE WHEN `average_score` IS NULL THEN 1 ELSE 0 END) AS missing_average_score
FROM students_performance;

-- Scores outside the valid range of 0 to 100
SELECT *
FROM students_performance
WHERE `math score` NOT BETWEEN 0 AND 100
   OR `reading score` NOT BETWEEN 0 AND 100
   OR `writing score` NOT BETWEEN 0 AND 100;

-- Completely duplicated student records
SELECT
    gender,
    `race/ethnicity`,
    `parental level of education`,
    lunch,
    `test preparation course`,
    `math score`,
    `reading score`,
    `writing score`,
    COUNT(*) AS duplicate_count
FROM students_performance
GROUP BY
    gender,
    `race/ethnicity`,
    `parental level of education`,
    lunch,
    `test preparation course`,
    `math score`,
    `reading score`,
    `writing score`
HAVING COUNT(*) > 1;


-- 4. Overall Academic Performance

-- Enrollment, average scores, and highest and lowest results
SELECT
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS overall_math_average,
    ROUND(AVG(`reading score`), 2) AS overall_reading_average,
    ROUND(AVG(`writing score`), 2) AS overall_writing_average,
    ROUND(AVG(`total_score`), 2) AS overall_total_average,
    MAX(`total_score`) AS highest_total_score,
    MIN(`total_score`) AS lowest_total_score,
    MAX(`average_score`) AS highest_average_score,
    MIN(`average_score`) AS lowest_average_score
FROM students_performance;


-- 5. Gender-wise Analysis

-- Which gender has the highest average performance across all three subjects?
SELECT
    gender,
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
GROUP BY gender
ORDER BY avg_total_score DESC;


-- 6. Test Preparation Analysis

-- How does completing the test preparation course affect average performance?
SELECT
    `test preparation course`,
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
GROUP BY `test preparation course`
ORDER BY avg_total_score DESC;

-- What percentage of students completed the course?
SELECT
    `test preparation course`,
    COUNT(*) AS total_students,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM students_performance),
        2
    ) AS completion_percentage
FROM students_performance
GROUP BY `test preparation course`
ORDER BY completion_percentage DESC;


-- 7. Parental Education Analysis

-- How does parental education level relate to performance in each subject?
SELECT
    `parental level of education`,
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
GROUP BY `parental level of education`
ORDER BY avg_total_score DESC;


-- 8. Lunch Category Analysis

-- Is lunch type related to average performance?
SELECT
    lunch,
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
GROUP BY lunch
ORDER BY avg_total_score DESC;

-- Which lunch category has more students scoring 80 or above in all three subjects?
SELECT
    lunch,
    COUNT(*) AS high_performing_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score
FROM students_performance
WHERE `math score` >= 80
  AND `reading score` >= 80
  AND `writing score` >= 80
GROUP BY lunch
ORDER BY high_performing_students DESC;


-- 9. Subject-wise Performance

-- Which subject has the highest overall average score?
SELECT
    'Mathematics' AS subject,
    ROUND(AVG(`math score`), 2) AS average_score
FROM students_performance

UNION ALL

SELECT
    'Reading' AS subject,
    ROUND(AVG(`reading score`), 2) AS average_score
FROM students_performance

UNION ALL

SELECT
    'Writing' AS subject,
    ROUND(AVG(`writing score`), 2) AS average_score
FROM students_performance

ORDER BY average_score DESC;

-- What percentage of students scored 40 or above in each subject?
SELECT
    COUNT(*) AS total_students,
    ROUND(
        SUM(CASE WHEN `math score` >= 40 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS math_pass_percentage,
    ROUND(
        SUM(CASE WHEN `reading score` >= 40 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS reading_pass_percentage,
    ROUND(
        SUM(CASE WHEN `writing score` >= 40 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS writing_pass_percentage
FROM students_performance;


-- 10. High and Low Performers

-- Students who scored more than 80 in mathematics
SELECT
    gender,
    `math score`,
    `reading score`,
    `writing score`
FROM students_performance
WHERE `math score` > 80;

-- Students who scored above 80 in both math and reading
SELECT
    gender,
    `math score`,
    `reading score`,
    `writing score`
FROM students_performance
WHERE `math score` > 80
  AND `reading score` > 80;

-- Students who scored above 90 in math or reading
SELECT
    gender,
    `math score`,
    `reading score`
FROM students_performance
WHERE `math score` > 90
   OR `reading score` > 90;

-- Top 10 students by total score
SELECT
    gender,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`,
    ROUND(`average_score`, 2) AS average_score
FROM students_performance
ORDER BY
    `total_score` DESC,
    `average_score` DESC
LIMIT 10;

-- 10 lowest-performing students by total score
SELECT
    gender,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`,
    ROUND(`average_score`, 2) AS average_score
FROM students_performance
ORDER BY
    `total_score` ASC,
    `average_score` ASC
LIMIT 10;

-- Students who scored 90 or above in all three subjects
SELECT
    COUNT(*) AS total_high_achievers,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
WHERE `math score` >= 90
  AND `reading score` >= 90
  AND `writing score` >= 90;


-- 11. Performance Level Analysis

-- How are students distributed across performance levels?
SELECT
    performance_level,
    COUNT(*) AS total_students,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM students_performance),
        2
    ) AS percentage
FROM students_performance
GROUP BY performance_level
ORDER BY total_students DESC;

-- How many students fall into each score range based on their average score?
SELECT
    CASE
        WHEN `average_score` >= 80 THEN 'High Performer'
        WHEN `average_score` >= 60 THEN 'Average Performer'
        WHEN `average_score` >= 40 THEN 'Low Performer'
        ELSE 'Very Low Performer'
    END AS score_category,
    COUNT(*) AS total_students,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM students_performance),
        2
    ) AS percentage
FROM students_performance
GROUP BY score_category
ORDER BY total_students DESC;


-- 12. Advanced SQL Analysis

-- How many students have an average score above the overall average?
SELECT
    COUNT(*) AS above_average_students,
    ROUND(AVG(`average_score`), 2) AS avg_score_of_selected_students,
    ROUND(
        (SELECT AVG(`average_score`)
         FROM students_performance), 2
    ) AS overall_average_score
FROM students_performance
WHERE `average_score` >
      (SELECT AVG(`average_score`)
       FROM students_performance);

-- How many students score below the overall average in each subject?
SELECT
    COUNT(*) AS total_students,
    SUM(CASE
        WHEN `math score` < (
            SELECT AVG(`math score`)
            FROM students_performance
        ) THEN 1 ELSE 0
    END) AS below_avg_math_students,
    SUM(CASE
        WHEN `reading score` < (
            SELECT AVG(`reading score`)
            FROM students_performance
        ) THEN 1 ELSE 0
    END) AS below_avg_reading_students,
    SUM(CASE
        WHEN `writing score` < (
            SELECT AVG(`writing score`)
            FROM students_performance
        ) THEN 1 ELSE 0
    END) AS below_avg_writing_students
FROM students_performance;

-- Which parental education groups have an average total score above the overall average?
SELECT
    `parental level of education`,
    COUNT(*) AS total_students,
    ROUND(AVG(`total_score`), 2) AS avg_total_score
FROM students_performance
GROUP BY `parental level of education`
HAVING AVG(`total_score`) >
    (SELECT AVG(`total_score`)
     FROM students_performance)
ORDER BY avg_total_score DESC;


-- 13. CTEs and Window Functions

-- Rank students by total score (top 20)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY `total_score` DESC
    ) AS student_rank,
    gender,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`,
    ROUND(`average_score`, 2) AS average_score
FROM students_performance
ORDER BY student_rank
LIMIT 20;

-- How RANK() and DENSE_RANK() treat students with the same total score
SELECT
    RANK() OVER (
        ORDER BY `total_score` DESC
    ) AS student_rank,
    DENSE_RANK() OVER (
        ORDER BY `total_score` DESC
    ) AS dense_student_rank,
    gender,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`
FROM students_performance
ORDER BY `total_score` DESC
LIMIT 20;

-- Top 5 total scores within each gender
WITH student_ranking AS (
    SELECT
        gender,
        `math score`,
        `reading score`,
        `writing score`,
        `total_score`,
        DENSE_RANK() OVER (
            PARTITION BY gender
            ORDER BY `total_score` DESC
        ) AS gender_rank
    FROM students_performance
)
SELECT
    gender,
    gender_rank,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`
FROM student_ranking
WHERE gender_rank <= 5
ORDER BY gender, gender_rank;

-- Each subject's average compared with the average across all three subjects
WITH subject_analysis AS (
    SELECT
        'Mathematics' AS subject,
        ROUND(AVG(`math score`), 2) AS avg_score
    FROM students_performance

    UNION ALL

    SELECT
        'Reading' AS subject,
        ROUND(AVG(`reading score`), 2) AS avg_score
    FROM students_performance

    UNION ALL

    SELECT
        'Writing' AS subject,
        ROUND(AVG(`writing score`), 2) AS avg_score
    FROM students_performance
)
SELECT
    subject,
    avg_score,
    ROUND(AVG(avg_score) OVER (), 2) AS overall_subject_average,
    ROUND(avg_score - AVG(avg_score) OVER (), 2) AS difference_from_average
FROM subject_analysis
ORDER BY avg_score DESC;


-- 14. Views and Final Summary

-- Reusable report with student details, total scores and performance levels
CREATE OR REPLACE VIEW student_performance_report AS
SELECT
    gender,
    `parental level of education`,
    `test preparation course`,
    `math score`,
    `reading score`,
    `writing score`,
    `total_score`,
    ROUND(`average_score`, 2) AS average_score,
    performance_level
FROM students_performance;

-- Records from the saved report
SELECT *
FROM student_performance_report
LIMIT 10;

-- Key figures for the whole dataset
SELECT
    COUNT(*) AS total_students,
    ROUND(AVG(`math score`), 2) AS avg_math_score,
    ROUND(AVG(`reading score`), 2) AS avg_reading_score,
    ROUND(AVG(`writing score`), 2) AS avg_writing_score,
    ROUND(AVG(`total_score`), 2) AS avg_total_score,
    SUM(CASE WHEN `average_score` >= 80 THEN 1 ELSE 0 END) AS high_performing_students,
    SUM(CASE WHEN `average_score` < 40 THEN 1 ELSE 0 END) AS low_performing_students,
    SUM(CASE WHEN `test preparation course` = 'completed' THEN 1 ELSE 0 END) AS students_completed_preparation
FROM students_performance;