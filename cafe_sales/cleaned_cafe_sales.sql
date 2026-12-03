
## 9006 Rows
SELECT COUNT(*)
FROM dirty_cafe_sales;

##########################################################################

#1 DUPLICATE THE TABLE

DROP TABLE IF EXISTS cleaned_cafe_sales;

CREATE TABLE cleaned_cafe_sales
LIKE dirty_cafe_sales;

INSERT INTO cleaned_cafe_sales
SELECT *
FROM dirty_cafe_sales;

## 9006 Rows
SELECT COUNT(*)
FROM cleaned_cafe_sales;

#############################################################################################

#2 Getting to know the data

DESCRIBE cleaned_cafe_sales;

SELECT *
FROM cleaned_cafe_sales
LIMIT 10;

SELECT Item, `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Item, `Price Per Unit`;

SELECT `Payment Method`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY `Payment Method`;

SELECT DISTINCT Location, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Location;

SELECT DISTINCT `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY `Price Per Unit`;

############################################################################################

#3 Cleaning the text (Whitespaces)
# No Text To Clean Here

SELECT COUNT(*) FROM cleaned_cafe_sales
WHERE CHAR_LENGTH(`Transaction ID`) <> CHAR_LENGTH(TRIM(`Transaction ID`))
   OR CHAR_LENGTH(Item) <> CHAR_LENGTH(TRIM(Item))
   OR CHAR_LENGTH(`Payment Method`) <> CHAR_LENGTH(TRIM(`Payment Method`))
   OR CHAR_LENGTH(Location) <> CHAR_LENGTH(TRIM(Location));
   
##########################################################################

#4 Standardize and Handle Missing Values

START TRANSACTION;

UPDATE cleaned_cafe_sales
SET Item = CASE
    WHEN `Price Per Unit` = 1 AND (TRIM(COALESCE(Item, '')) = '' OR UPPER(Item) IN ('UNKNOWN', 'ERROR')) THEN 'Cookie'
	WHEN `Price Per Unit` = 2 AND (TRIM(COALESCE(Item, '')) = '' OR UPPER(Item) IN ('UNKNOWN', 'ERROR')) THEN 'Coffee'
    WHEN `Price Per Unit` = 5 AND (TRIM(COALESCE(Item, '')) = '' OR UPPER(Item) IN ('UNKNOWN', 'ERROR')) THEN 'Salad'
    WHEN `Price Per Unit` = 1.5 AND (TRIM(COALESCE(Item, '')) = '' OR UPPER(Item) IN ('UNKNOWN', 'ERROR')) THEN 'Tea'
    WHEN `Price Per Unit` IN (3, 4) AND (TRIM(COALESCE(Item, '')) = '' OR UPPER(Item) = 'ERROR') THEN 'UNKNOWN'
    ELSE Item
END;

# 859 Rows Handled
SELECT Item, `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Item, `Price Per Unit`;

COMMIT;

START TRANSACTION;

UPDATE cleaned_cafe_sales
SET `Payment Method` = 'UNKNOWN' 
WHERE TRIM(COALESCE(`Payment Method`, '')) = '' OR UPPER(`Payment Method`) = 'ERROR';

-- 2581 Rows Handled --
SELECT `Payment Method`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY `Payment Method`;

COMMIT;


-- 3265 need to be handled
SELECT Location, COUNT(*)
FROM cleaned_cafe_sales
WHERE TRIM(COALESCE(Location, '')) = '' OR UPPER(Location) IN ('UNKNOWN', 'ERROR')
GROUP BY Location;

START TRANSACTION;

UPDATE cleaned_cafe_sales
SET Location = 'UNKNOWN'
WHERE TRIM(COALESCE(Location, '')) = '' OR UPPER(Location) = 'ERROR';

-- 3265 Rows Handled --
SELECT Location, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Location;

COMMIT;

-- 862 Rows Need To Be Handled
SELECT COUNT(*)
FROM cleaned_cafe_sales
WHERE Quantity * `Price Per Unit` <> `Total Spent`;

START TRANSACTION;

UPDATE cleaned_cafe_sales
SET `Total Spent` = Quantity * `Price Per Unit`
WHERE Quantity * `Price Per Unit` <> `Total Spent`;

-- 862 Rows Handled
SELECT COUNT(*)
FROM cleaned_cafe_sales
WHERE Quantity * `Price Per Unit` <> `Total Spent`;

COMMIT;

SELECT *
FROM cleaned_cafe_sales;

-- 410 Rows Need To Be Handled
SELECT DISTINCT `Transaction Date`, COUNT(*) 
FROM cleaned_cafe_sales
WHERE `Transaction Date` NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
   OR `Transaction Date` IS NULL
GROUP BY `Transaction Date`;

START TRANSACTION;

UPDATE cleaned_cafe_sales
SET `Transaction Date` = NULL
WHERE `Transaction Date` NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
   OR TRIM(`Transaction Date`) = '';
   
-- 410 Rows Handled
SELECT DISTINCT `Transaction Date`, COUNT(*) 
FROM cleaned_cafe_sales
WHERE `Transaction Date` NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
   OR `Transaction Date` IS NULL
GROUP BY `Transaction Date`;

 COMMIT;
 
 #########################################################################
 
#5 Remove Duplicates
-- No Duplicates Found & NULL Values Found In Transaction ID

SELECT `Transaction ID`, COUNT(*) AS copies
FROM cleaned_cafe_sales
GROUP BY `Transaction ID` 
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS missing_transaction_ids
FROM cleaned_cafe_sales
WHERE `Transaction ID` IS NULL;

