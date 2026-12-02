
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

-- ## UPDATE FOR TEA PRODUCT
-- UPDATE cleaned_cafe_sales
-- SET Item = 'Tea'
-- WHERE Item <> 'Tea' 
-- AND `Price Per Unit` = 1.5;

-- ## UPDATE FOR COFFEE PRODUCT
-- UPDATE cleaned_cafe_sales
-- SET Item = 'Coffee'
-- WHERE Item <> 'Coffee' 
-- AND `Price Per Unit` = 2;

-- ## UPDATE FOR CAKE PRODUCT
-- UPDATE cleaned_cafe_sales
-- SET Item = 'Cake'
-- WHERE Item <> 'Cake';

############################################################################################

#1 

SELECT *
FROM cleaned_cafe_sales;