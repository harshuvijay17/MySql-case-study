USE classicmodels;
SHOW TABLES;
SELECT * FROM customers;

#Q1. SELECT clause with WHERE, AND, DISTINCT, Wild Card (LIKE)

SELECT employeeNumber,firstName,lastName
FROM employees
WHERE jobTitle = 'Sales Rep'
AND reportsTo = 1102;

SELECT DISTINCT productLine
FROM products
WHERE productLine LIKE '%cars';

#Q2. CASE STATEMENTS for Segmentation
SELECT customerNumber,customerName,
CASE WHEN country IN ('USA', 'Canada')
THEN 'North America'
WHEN country IN ('UK', 'France', 'Germany')
THEN 'Europe'ELSE 'Other'
END AS CustomerSegment
FROM customers;

#Q3. GROUP BY, AGGREGATE FUNCTIONS, HAVING, DATE FUNCTIONS
SELECT productCode,
SUM(quantityOrdered) AS Total_Order_Quantity
FROM orderdetails
GROUP BY productCode
ORDER BY Total_Order_Quantity DESC
LIMIT 10;

SELECT MONTHNAME(paymentDate) AS Month_Name,
COUNT(*) AS Total_Payments
FROM payments
GROUP BY MONTHNAME(paymentDate)
HAVING COUNT(*) > 20
ORDER BY Total_Payments DESC;

#Q4. CONSTRAINTS: Primary, key, foreign key, Unique, check, not null, default

CREATE DATABASE Customers_Orders;
USE Customers_Orders;
CREATE TABLE Customers (
customer_id INT PRIMARY KEY AUTO_INCREMENT,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
email VARCHAR(255) UNIQUE,
phone_number VARCHAR(20));
SHOW tables;
INSERT INTO Customers (customer_id, first_name, last_name, email, phone_number) 
VALUES ('1', 'Harshu', 'Vijay', 'Harsh@email.com', '1234567891');
INSERT INTO Customers (customer_id, first_name, last_name, email, phone_number)
Values ('2', 'Sush', 'Vijay', 'Sushh@email.com', '1234567890');
Select * from Customers;

CREATE TABLE Orders (order_id INT PRIMARY KEY AUTO_INCREMENT,customer_id INT,order_date DATE,total_amount DECIMAL(10,2),
CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES Customers(customer_id),
CONSTRAINT chk_total_amount
CHECK (total_amount > 0));
insert into Orders (order_id,customer_id,order_date,total_amount)
Values ('1001','1','18-05-2026','35000');
insert into Orders (order_id,customer_id,order_date,total_amount)
Values ('1002','2','2026-05-22','45000');
Select* from Orders;


#Q5. JOINS
USE classicmodels;
SELECT c.country,
COUNT(o.orderNumber) AS Order_Count
FROM customers c
JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.country
ORDER BY Order_Count DESC
LIMIT 5;

#Q6. SELF JOIN
CREATE TABLE project (EmployeeID INT PRIMARY KEY AUTO_INCREMENT,FullName VARCHAR(50) NOT NULL,Gender ENUM('Male', 'Female'),
ManagerID INT);

INSERT INTO project (EmployeeID,FullName, Gender, ManagerID)
VALUES
(1,'Pranaya', 'Male', 3),
(2,'Priyanka', 'Female', 1),
(3,'Preety', 'Female', NULL),
(4,'Anurag', 'Male', 1),
(5,'Sambit', 'Male', 1),
(6,'Rajesh','Male',3),
(7,'Hina','Female',3);
select * from project;

SELECT 
    manager.FullName AS "Manager_Name",
    employee.FullName AS "Employee_Name"
FROM project employee
JOIN project manager ON employee.ManagerID = manager.EmployeeID
ORDER BY manager.FullName;

#Q7. DDL Commands: Create, Alter, Rename
CREATE TABLE facility (Facility_ID INT,Name VARCHAR(100),State VARCHAR(100),Country VARCHAR(100));
ALTER TABLE facility
MODIFY Facility_ID INT PRIMARY KEY AUTO_INCREMENT;
ALTER TABLE facility
ADD city VARCHAR(100) NOT NULL
AFTER Name;
desc facility;

#Q8. Views in SQL
CREATE VIEW product_category_sales AS SELECT
pl.productLine,
SUM(od.quantityOrdered * od.priceEach) AS total_sales,
COUNT(DISTINCT o.orderNumber) AS number_of_orders
FROM productlines pl
JOIN products p
ON pl.productLine = p.productLine
JOIN orderdetails od
ON p.productCode = od.productCode
JOIN orders o
ON od.orderNumber = o.orderNumber
GROUP BY pl.productLine;

SELECT * FROM product_category_sales;

#Q9. Stored Procedures in SQL with parameters

DELIMITER //
CREATE PROCEDURE Get_country_payments (IN p_year INT,IN p_country VARCHAR(50))
BEGIN
SELECT
YEAR(pay.paymentDate) AS Year,c.country,CONCAT(ROUND(SUM(pay.amount)/1000,0), 'K') AS Total_Amount
FROM customers c
JOIN payments pay
ON c.customerNumber = pay.customerNumber
WHERE YEAR(pay.paymentDate) = p_year
AND c.country = p_country
GROUP BY YEAR(pay.paymentDate), c.country;
END //
DELIMITER ;

CALL Get_country_payments(2003, 'France');

#Q10. Window functions - Rank, dense_rank, lead and lag

SELECT c.customerNumber,c.customerName,
COUNT(o.orderNumber) AS Order_count,
RANK() OVER (ORDER BY COUNT(o.orderNumber) DESC) AS order_frequency_ranking
FROM customers c
JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName;

SELECT YEAR(orderDate) AS Year,
MONTHNAME(orderDate) AS Month_Name,
COUNT(orderNumber) AS Total_Orders,
CONCAT(ROUND((COUNT(orderNumber)-LAG(COUNT(orderNumber))
OVER (ORDER BY YEAR(orderDate), MONTH(orderDate)))
/LAG(COUNT(orderNumber))
OVER (ORDER BY YEAR(orderDate), MONTH(orderDate))* 100,0),'%') AS YoY_Percentage
FROM orders
GROUP BY
YEAR(orderDate),
MONTH(orderDate),
MONTHNAME(orderDate);

#Q11.Subqueries and their applications

SELECT productLine,
COUNT(productCode) AS Product_Count
FROM products
WHERE buyPrice >
(SELECT AVG(buyPrice)FROM products)
GROUP BY productLine;

#Q12. ERROR HANDLING
CREATE TABLE Emp_EH (EmpID INT PRIMARY KEY,EmpName VARCHAR(100),EmailAddress VARCHAR(100));
DELIMITER //
CREATE PROCEDURE Insert_Emp_EH (IN p_EmpID INT,IN p_EmpName VARCHAR(100),IN p_Email VARCHAR(100))
BEGIN
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
SELECT 'Error occurred' AS Message;
END;
INSERT INTO Emp_EH
VALUES (p_EmpID, p_EmpName, p_Email);
SELECT 'Data Inserted Successfully' AS Message;
END //
DELIMITER ;
CALL Insert_Emp_EH(2, 'harsh', 'harsh@gmail.com');

#Q13. TRIGGERS

CREATE TABLE Emp_BIT (Name VARCHAR(100),
Occupation VARCHAR(100),
Working_date DATE,
Working_hours INT);

INSERT INTO Emp_BIT VALUES
('Robin', 'Scientist', '2020-10-04', 12),
('Warner', 'Engineer', '2020-10-04', 10),
('Peter', 'Actor', '2020-10-04', 13),
('Marco', 'Doctor', '2020-10-04', 14),
('Brayden', 'Teacher', '2020-10-04', 12),
('Antonio', 'Business', '2020-10-04', 11);

DELIMITER //
CREATE TRIGGER before_insert_working_hours
BEFORE INSERT
ON Emp_BIT
FOR EACH ROW
BEGIN IF NEW.Working_hours < 0 THEN
SET NEW.Working_hours = ABS(NEW.Working_hours);
END IF;
END //
DELIMITER ;

INSERT INTO Emp_BIT
VALUES ('Chris', 'Analyst', '2020-10-05', -8);
SELECT * FROM Emp_BIT;









