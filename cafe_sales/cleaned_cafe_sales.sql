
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

#1 Getting to know the data

DESCRIBE cleaned_cafe_sales;

SELECT *
FROM cleaned_cafe_sales
LIMIT 10;

SELECT DISTINCT Item, `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Item, `Price Per Unit`;

SELECT DISTINCT `Payment Method`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY `Payment Method`;

SELECT DISTINCT Location, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY Location;

SELECT DISTINCT `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
GROUP BY `Price Per Unit`;

############################################################################################

#2 Cleaning the text (Whitespaces)
# No Text To Clean Here

SELECT COUNT(*) FROM cleaned_cafe_sales
WHERE CHAR_LENGTH(`Transaction ID`) <> CHAR_LENGTH(TRIM(`Transaction ID`))
   OR CHAR_LENGTH(Item) <> CHAR_LENGTH(TRIM(Item))
   OR CHAR_LENGTH(`Payment Method`) <> CHAR_LENGTH(TRIM(`Payment Method`))
   OR CHAR_LENGTH(Location) <> CHAR_LENGTH(TRIM(Location));
   
##########################################################################

#3 Standardize and Handle Missing Values
# 492 Rows Handled

SELECT DISTINCT Item, `Price Per Unit`, COUNT(*)
FROM cleaned_cafe_sales
WHERE `Price Per Unit` = 3
GROUP BY Item;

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

COMMIT;

SELECT *
FROM cleaned_cafe_sales;

