CREATE DATABASE SalesManagement;
USE SalesManagement;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender TINYINT NOT NULL,
    birth_date DATE NOT NULL
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name,email,gender,birth_date) VALUES
('Nguyen Van A','a@gmail.com',1,'2002-05-10'),
('Tran Thi B','b@gmail.com',0,'1999-08-15'),
('Le Van C','c@gmail.com',1,'2001-01-20'),
('Pham Thi D','d@gmail.com',0,'1997-11-30'),
('Hoang Van E','e@gmail.com',1,'1995-03-18');

INSERT INTO Category(category_name) VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('The thao');

INSERT INTO Product(product_name,price,category_id) VALUES
('Laptop Dell',25000000,1),
('iPhone 15',30000000,1),
('Ao Hoodie',500000,2),
('Noi Chien Khong Dau',2000000,3),
('Sach SQL',250000,4),
('Giay Chay Bo',1500000,5),
('Tai Nghe Bluetooth',800000,1);

INSERT INTO Orders(customer_id,order_date) VALUES
(1,'2025-01-01'),
(2,'2025-01-03'),
(1,'2025-02-10'),
(3,'2025-02-15'),
(5,'2025-03-01');

INSERT INTO Order_Detail(order_id,product_id,quantity,unit_price) VALUES
(1,1,1,25000000),
(1,7,2,800000),
(2,3,3,500000),
(3,2,1,30000000),
(4,5,2,250000),
(5,6,1,1500000),
(5,4,1,2000000);

SELECT
    c.full_name AS customer_name,
    c.email AS customer_email,
    CASE
        WHEN c.gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS gender_text
FROM Customer c;

SELECT
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT
    o.order_id,
    c.full_name,
    o.order_date
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT
    ca.category_name,
    COUNT(p.product_id) AS total_products
FROM Category ca
INNER JOIN Product p
ON ca.category_id = p.category_id
GROUP BY ca.category_id, ca.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT
    product_name,
    price
FROM Product
WHERE price > (
    SELECT AVG(price)
    FROM Product
);

SELECT
    *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM Orders
);

SELECT
    ca.category_name,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category ca
INNER JOIN Product p
ON ca.category_id = p.category_id
INNER JOIN Order_Detail od
ON p.product_id = od.product_id
GROUP BY ca.category_id, ca.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(revenue_sum) * 1.2
    FROM (
        SELECT
            SUM(od2.quantity * od2.unit_price) AS revenue_sum
        FROM Category ca2
        INNER JOIN Product p2
        ON ca2.category_id = p2.category_id
        INNER JOIN Order_Detail od2
        ON p2.product_id = od2.product_id
        GROUP BY ca2.category_id
    ) AS revenue_table
);

SELECT
    p.product_name,
    p.price,
    ca.category_name
FROM Product p
INNER JOIN Category ca
ON p.category_id = ca.category_id
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p.category_id
);

SELECT
    full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Dien tu'
            )
        )
    )
);