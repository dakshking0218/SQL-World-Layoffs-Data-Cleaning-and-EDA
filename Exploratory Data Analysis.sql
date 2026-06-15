USE world_layoffs;
GO

/*
EXPLORATORY DATA ANALYSIS - WORLD LAYOFFS DATASET

Key Questions:
1. Which companies had the largest layoffs?
2. Which industries were affected the most?
3. Which countries had the highest layoffs?
4. Layoffs trend over time
5. Rolling layoffs growth
6. Top companies with layoffs each year

*/


-- 1. COMPANIES WITH 100% LAYOFFS
SELECT *
FROM layoffs_staging
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;




-- 2. COMPANIES WITH THE LARGEST TOTAL LAYOFFS
SELECT 
    company,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY company
ORDER BY total_laid_off DESC;



-- 3. INDUSTRIES WITH THE MOST LAYOFFS
SELECT 
    industry,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY industry
ORDER BY total_laid_off DESC;



-- 4. COUNTRIES WITH THE MOST LAYOFFS
SELECT 
    country,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY country
ORDER BY total_laid_off DESC;



-- 5. LAYOFFS BY YEAR
SELECT 
    YEAR(date) AS year,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY YEAR(date)
ORDER BY year DESC;



-- 6. LAYOFFS BY MONTH
SELECT 
    YEAR(date) AS year,
    MONTH(date) AS month,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY YEAR(date), MONTH(date)
ORDER BY year, month;



-- 7. ROLLING TOTAL OF LAYOFFS OVER TIME
WITH monthly_layoffs AS
(
    SELECT 
        YEAR(date) AS year,
        MONTH(date) AS month,
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging
    WHERE YEAR(date) IS NOT NULL
    GROUP BY YEAR(date), MONTH(date)
)

SELECT 
    year,
    month,
    total_laid_off,
    SUM(total_laid_off) OVER(ORDER BY year, month) AS rolling_total
FROM monthly_layoffs
ORDER BY year, month;



-- 8. TOP 5 COMPANIES WITH LAYOFFS EACH YEAR
WITH company_year AS
(
    SELECT 
        company,
        YEAR(date) AS year,
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging
    WHERE YEAR(date) IS NOT NULL
    GROUP BY company, YEAR(date)
),

ranked_companies AS
(
    SELECT *,
        DENSE_RANK() OVER(
            PARTITION BY year
            ORDER BY total_laid_off DESC
        ) AS ranking
    FROM company_year
)

SELECT *
FROM ranked_companies
WHERE ranking <= 5
ORDER BY year, ranking;