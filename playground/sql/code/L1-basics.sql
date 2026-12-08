SELECT name, city
FROM customers;

-- Q2
SELECT
    name          AS product_name,
    price         AS unit_price,
    stock,
    price * stock AS inventory_value
FROM products;
