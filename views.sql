USE walmart_db;

CREATE OR REPLACE VIEW vw_product_summary AS
SELECT
    product_id,
    sku,
    gtin,
    upc,
    product_name,
    brand,
    seller,
    category_name,
    root_category_name,
    free_returns,
    timestamp
FROM products;
SELECT * FROM vw_product_summary
LIMIT 10;

CREATE OR REPLACE VIEW vw_product_pricing AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    pp.final_price,
    pp.initial_price,
    pp.discount,
    pp.unit_price,
    pp.unit,
    pp.currency
FROM products p
LEFT JOIN product_prices pp
    ON p.product_id = pp.product_id;
    
    SELECT * FROM vw_product_pricing
LIMIT 10;

CREATE OR REPLACE VIEW vw_product_ratings AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    rs.rating,
    rs.review_count,
    rs.five_stars,
    rs.four_stars,
    rs.three_stars,
    rs.two_stars,
    rs.one_star
FROM products p
LEFT JOIN rating_summary rs
    ON p.product_id = rs.product_id;
    SELECT * FROM vw_product_ratings
LIMIT 10;


CREATE OR REPLACE VIEW vw_product_availability AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    a.available_for_delivery,
    a.available_for_pickup,
    a.free_returns
FROM products p
LEFT JOIN availability a
    ON p.product_id = a.product_id;
    SELECT * FROM vw_product_availability
LIMIT 10;

CREATE OR REPLACE VIEW vw_product_categories AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    pc.category_level,
    pc.category_name
FROM products p
LEFT JOIN product_categories pc
    ON p.product_id = pc.product_id;
    
    SELECT * FROM vw_product_categories
LIMIT 10;

CREATE OR REPLACE VIEW vw_product_reviews AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,
    pr.review_no,
    pr.reviewer_name,
    pr.rating,
    pr.review_title,
    pr.review_text
FROM products p
LEFT JOIN product_reviews pr
    ON p.product_id = pr.product_id;
    
    SELECT * FROM vw_product_reviews
LIMIT 10;


---------------- stored procedure-------------;

USE walmart_db;

DELIMITER //

CREATE PROCEDURE GetProductById(IN p_product_id BIGINT)
BEGIN
    SELECT *
    FROM vw_product_summary
    WHERE product_id = p_product_id;
END //

DELIMITER ;

SELECT product_id
FROM products
LIMIT 1;

CALL GetProductById(10291017);

DELIMITER //

CREATE PROCEDURE GetProductsByBrand(IN p_brand VARCHAR(255))
BEGIN
    SELECT *
    FROM vw_product_summary
    WHERE brand = p_brand;
END //

DELIMITER ;

SELECT DISTINCT brand
FROM products
WHERE brand IS NOT NULL
LIMIT 10;
CALL GetProductsByBrand('Aceur');

DELIMITER //

CREATE PROCEDURE GetProductsByPriceRange(
    IN p_min_price DECIMAL(10,2),
    IN p_max_price DECIMAL(10,2)
)
BEGIN
    SELECT *
    FROM vw_product_pricing
    WHERE final_price BETWEEN p_min_price AND p_max_price
    ORDER BY final_price;
END //

DELIMITER ;
CALL GetProductsByPriceRange(10, 50);
DELIMITER //

CREATE PROCEDURE GetProductsByMinRating(IN p_min_rating DECIMAL(3,2))
BEGIN
    SELECT *
    FROM vw_product_ratings
    WHERE rating >= p_min_rating
    ORDER BY rating DESC;
END //

DELIMITER ;
CALL GetProductsByMinRating(4.0);

DELIMITER //

CREATE PROCEDURE GetProductsByCategory(IN p_category_name VARCHAR(255))
BEGIN
    SELECT DISTINCT
        product_id,
        product_name,
        brand,
        category_name
    FROM vw_product_categories
    WHERE category_name = p_category_name;
END //

DELIMITER ;

SELECT DISTINCT category_name
FROM product_categories
WHERE category_name IS NOT NULL
LIMIT 10;
CALL GetProductsByCategory('Makeup');