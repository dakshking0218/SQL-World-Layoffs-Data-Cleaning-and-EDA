USE world_layoffs;
GO

/*
DATA CLEANING PROJECT - WORLD LAYOFFS DATASET
Steps:
1. Remove Duplicates
2. Standardize Data
3. Handle Null / Blank Values
4. Remove Unnecessary Rows
*/


-- 1. CREATE STAGING TABLE
SELECT *
INTO layoffs_staging
FROM layoffs;



-- 2. REMOVE DUPLICATES
WITH duplicate_cte AS
(
    SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY company, location, industry,
        total_laid_off, percentage_laid_off, [date],
        stage, country, funds_raised_millions
        ORDER BY (SELECT NULL)
    ) AS row_num
    FROM layoffs_staging
)

DELETE
FROM duplicate_cte
WHERE row_num > 1;



-- 3. STANDARDIZE DATA
-- Remove leading and trailing spaces from company names
UPDATE layoffs_staging
SET company = TRIM(company);



-- Fix country name inconsistency
UPDATE layoffs_staging
SET country = 'United States'
WHERE country LIKE 'United States%';



-- Convert date column from text to DATE datatype
UPDATE layoffs_staging
SET [date] = TRY_CONVERT(DATE, [date], 101);

ALTER TABLE layoffs_staging
ALTER COLUMN [date] DATE;



-- 4. HANDLE NULL OR BLANK VALUES
-- Convert blank values in percentage_laid_off to NULL
UPDATE layoffs_staging
SET percentage_laid_off = NULL
WHERE LTRIM(RTRIM(percentage_laid_off)) = ''
   OR UPPER(LTRIM(RTRIM(percentage_laid_off))) = 'NULL';



-- Fill missing industry values using other rows
UPDATE t1
SET t1.industry = t2.industry
FROM layoffs_staging t1
JOIN layoffs_staging t2
    ON t1.company = t2.company
   AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
  AND (t2.industry IS NOT NULL AND t2.industry <> '');


-- 5. REMOVE ROWS WITH NO LAYOFF INFORMATION
DELETE
FROM layoffs_staging
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;