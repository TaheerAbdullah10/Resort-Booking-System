-- ============================================================
-- Resort Booking System — Queries
-- ============================================================

-- ============================================================
-- BASIC SELECTION AND FILTERING
-- ============================================================

-- List all food items and prices, with friendly column aliases
SELECT
    ItemName AS 'Dish Name',
    Price AS Cost
FROM Menu_Items;

-- Show all unique staff roles
SELECT DISTINCT Role FROM Staff;

-- Staff sorted by salary, highest to lowest
SELECT FullName, Role, Salary
FROM Staff
ORDER BY Salary DESC;

-- Top 3 most expensive room types
SELECT TOP 3 TypeName, BasePrice
FROM Room_Types
ORDER BY BasePrice DESC;

-- ============================================================
-- AGGREGATE FUNCTIONS
-- ============================================================

-- Total revenue from paid invoices
SELECT SUM(TotalAmount) AS TotalRevenue
FROM Invoices
WHERE PaymentStatus = 'Paid';

-- Average staff salary
SELECT AVG(Salary) AS AverageSalary
FROM Staff;

-- Total number of reservations
SELECT COUNT(ResID) AS TotalBookings
FROM Reservations;

-- Cheapest room type (starting rate)
SELECT MIN(BasePrice) AS StartingPrice
FROM Room_Types;

-- Highest single invoice amount
SELECT MAX(TotalAmount) AS HighestBill
FROM Invoices;

-- ============================================================
-- NESTED QUERIES / SUBQUERIES
-- ============================================================

-- Scalar subquery: staff earning above average salary
SELECT
    FullName,
    Role,
    Salary
FROM Staff
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Staff
);

-- Subquery with GROUP BY / HAVING: roles whose average salary
-- exceeds the company-wide average
SELECT
    Role,
    AVG(Salary) AS AverageRoleSalary
FROM Staff
GROUP BY Role
HAVING AVG(Salary) > (
    SELECT AVG(Salary)
    FROM Staff
);

-- Multi-row subquery (IN clause): customers who booked a
-- Presidential Suite
SELECT CustomerName, CustomerPhone
FROM Customers
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Reservations
    WHERE ResID IN (
        SELECT ResID
        FROM Rooms
        WHERE TypeID = (
            SELECT TypeID
            FROM Room_Types
            WHERE TypeName = 'Presidential Suite'
        )
    )
);

-- ============================================================
-- JOINS
-- ============================================================

-- Inner Join: Customers with confirmed reservations
SELECT
    c.CustomerID,
    c.CustomerName,
    r.ResID,
    r.CheckInDate,
    r.BookingStatus
FROM Customers c
INNER JOIN Reservations r ON c.CustomerID = r.CustomerID
WHERE r.BookingStatus = 'Confirmed';

-- Left Join: All customers, including those with no reservations
SELECT
    c.CustomerID,
    c.CustomerName,
    c.CustomerPhone,
    r.ResID,
    r.CheckInDate
FROM Customers c
LEFT JOIN Reservations r ON c.CustomerID = r.CustomerID;

-- Right Join: All rooms, including unbooked ones
SELECT
    rm.RoomNumber,
    rm.Status AS RoomStatus,
    r.ResID,
    r.CheckInDate
FROM Reservations r
RIGHT JOIN Rooms rm ON r.ResID = rm.ResID;

-- Full Outer Join: All reservations and invoices, to spot mismatches
SELECT
    r.ResID AS ReservationID,
    r.BookingStatus,
    i.InvoiceID,
    i.TotalAmount,
    i.PaymentStatus
FROM Reservations r
FULL OUTER JOIN Invoices i ON r.ResID = i.ResID;

-- Cross Join: every possible Room Type + Facility combination
SELECT
    rt.TypeName AS RoomType,
    f.FacilityName AS AddOnFacility,
    (rt.BasePrice + f.HourlyRate) AS PotentialBaseCost
FROM Room_Types rt
CROSS JOIN Facilities f
ORDER BY rt.TypeName;

-- Self Join: reservations checking in on the same date (rush-hour analysis)
SELECT
    A.ResID AS Reservation_1,
    B.ResID AS Reservation_2,
    A.CheckInDate
FROM Reservations A
JOIN Reservations B ON A.CheckInDate = B.CheckInDate
WHERE A.ResID < B.ResID;

-- Equi Join: reservation IDs with their invoice totals
SELECT
    r.ResID,
    r.CheckInDate,
    i.TotalAmount
FROM Reservations r
INNER JOIN Invoices i ON r.ResID = i.ResID;

-- ============================================================
-- UPDATE AND DELETE EXAMPLES
-- ============================================================

-- Update a customer's phone number
UPDATE Customers
SET CustomerPhone = '0300-9876543'
WHERE CustomerName = 'Sample Guest 1';

-- Give Housekeeping staff a 10% raise
UPDATE Staff
SET Salary = Salary * 1.10
WHERE Role = 'Housekeeping';

-- Remove a discontinued menu item
DELETE FROM Menu_Items
WHERE ItemID = 3;

-- Delete customers who registered but never made a reservation
DELETE FROM Customers
WHERE CustomerID NOT IN (
    SELECT DISTINCT CustomerID
    FROM Reservations
);
