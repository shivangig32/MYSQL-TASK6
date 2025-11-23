USE ecommerce_db;
SHOW TABLES;
DESCRIBE customers;
DESCRIBE orders;
DESCRIBE products;
DESCRIBE order_items;
DESCRIBE payments;
DESCRIBE addresses;

USE ecommerce_db;

-- 1) Simple IN subquery: orders by customers who are in a specific list (customer ids from addresses in 'Mumbai')
SELECT * 
FROM orders
WHERE customer_id IN (
  SELECT customer_id FROM addresses WHERE city = 'Mumbai'
);

-- 2) EXISTS (correlated subquery): orders that have at least one payment
SELECT o.order_id, o.customer_id, o.order_date
FROM orders o
WHERE EXISTS (
  SELECT 1 FROM payments p WHERE p.order_id = o.order_id
);

-- 3) Scalar subquery in SELECT: show order with total paid (single value subquery)
SELECT o.order_id, o.customer_id,
  (SELECT COALESCE(SUM(p.paid_amount),0) FROM payments p WHERE p.order_id = o.order_id) AS total_paid
FROM orders o
LIMIT 20;

-- 4) Correlated subquery in WHERE: customers whose total payments > 5000
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE (
  SELECT COALESCE(SUM(p.paid_amount),0) 
  FROM orders o JOIN payments p ON o.order_id = p.order_id
  WHERE o.customer_id = c.customer_id
) > 5000;

-- 5) Subquery in FROM (derived table): top 5 customers by total_paid
SELECT dt.customer_id, dt.total_paid
FROM (
  SELECT o.customer_id, COALESCE(SUM(p.paid_amount),0) AS total_paid
  FROM orders o
  LEFT JOIN payments p ON o.order_id = p.order_id
  GROUP BY o.customer_id
) AS dt
ORDER BY dt.total_paid DESC
LIMIT 5;

-- 6) Use EXISTS vs IN demonstration: products ordered vs not ordered
-- Products that have been ordered (using EXISTS)
SELECT p.product_id, p.name
FROM products p
WHERE EXISTS (
  SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
);

-- Products never ordered (using NOT EXISTS)
SELECT p.product_id, p.name
FROM products p
WHERE NOT EXISTS (
  SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
);

-- 7) Subquery with aggregation and HAVING (example)
SELECT o.customer_id, COUNT(o.order_id) AS num_orders, COALESCE(SUM(p.paid_amount),0) AS total_paid
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY o.customer_id
HAVING total_paid > 10000;

-- 8) Example: correlated scalar subquery to get last payment date per order
SELECT o.order_id, o.customer_id,
  (SELECT MAX(p.payment_date) FROM payments p WHERE p.order_id = o.order_id) AS last_payment_date
FROM orders o
LIMIT 20;