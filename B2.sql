CREATE DATABASE StoreManagement;
USE StoreManagement;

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
    stock INT NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name,email,gender,birth_date) VALUES
('Nguyen Van A','a@gmail.com',1,'2002-05-10'),
('Tran Thi B','b@gmail.com',0,'1998-07-21'),
('Le Van C','c@gmail.com',1,'2005-01-15'),
('Pham Thi D','d@gmail.com',0,'2001-12-09'),
('Hoang Van E','e@gmail.com',1,'1995-03-18');

INSERT INTO Category(category_name) VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('The thao');

INSERT INTO Product(product_name,price,stock,category_id) VALUES
('Laptop',25000000,10,1),
('Dien thoai',15000000,15,1),
('Ao thun',300000,50,2),
('Noi chien',2000000,20,3),
('Giay the thao',1200000,30,5),
('Sach SQL',250000,40,4),
('Tai nghe',800000,25,1);

INSERT INTO Orders(customer_id,order_date,status) VALUES
(1,'2025-01-01','Completed'),
(2,'2025-01-05','Completed'),
(1,'2025-02-01','Cancelled'),
(3,'2025-02-10','Completed'),
(5,'2025-03-01','Completed');

INSERT INTO Order_Detail(order_id,product_id,quantity,unit_price) VALUES
(1,1,1,25000000),
(1,7,2,800000),
(2,3,3,300000),
(3,2,1,15000000),
(4,6,2,250000),
(5,5,1,1200000),
(5,4,1,2000000);

UPDATE Product
SET price = 27000000
WHERE product_id = 1;

UPDATE Customer
SET email = 'newa@gmail.com'
WHERE customer_id = 1;

DELETE FROM Order_Detail
WHERE order_detail_id = 4;

SELECT
    full_name AS HoTen,
    email AS Email,
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS GioiTinh
FROM Customer;

SELECT
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT
    o.order_id,
    c.full_name,
    o.order_date,
    o.status
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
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
    c.category_name,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
INNER JOIN Order_Detail od
ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT
            SUM(od2.quantity * od2.unit_price) AS total_revenue
        FROM Category c2
        INNER JOIN Product p2
        ON c2.category_id = p2.category_id
        INNER JOIN Order_Detail od2
        ON p2.product_id = od2.product_id
        GROUP BY c2.category_id
    ) AS revenue_table
);

SELECT
    p.product_name,
    p.price,
    c.category_name
FROM Product p
INNER JOIN Category c
ON p.category_id = c.category_id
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