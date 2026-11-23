SELECT *
FROM dirty_cafe_sales;

## 9006 Rows
SELECT COUNT(*)
FROM dirty_cafe_sales;

SELECT *
FROM dirty_cafe_sales
WHERE `Price Per Unit` = 1.5;

## DUPLICATED THE TABLE
CREATE TABLE cleaned_cafe_sales
LIKE dirty_cafe_sales;

INSERT INTO cleaned_cafe_sales
SELECT *
FROM dirty_cafe_sales;

SELECT *
FROM cleaned_cafe_sales;

## 9006 Rows
SELECT COUNT(*)
FROM cleaned_cafe_sales;

SELECT  Item, Quantity, `Price Per Unit`, `Total Spent`
FROM cleaned_cafe_sales
WHERE `Price Per Unit` = 1.5;