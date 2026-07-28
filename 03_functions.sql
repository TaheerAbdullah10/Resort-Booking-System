-- ============================================================
-- Resort Booking System — User-Defined Functions
-- ============================================================

-- ------------------------------------------------------------
-- Scalar Function: Total amount a customer has historically paid
-- ------------------------------------------------------------
CREATE FUNCTION fn_GetCustomerTotalSpent
(
    @CustomerID INT
)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @TotalSpent DECIMAL(10, 2);

    SELECT @TotalSpent = SUM(i.TotalAmount)
    FROM Invoices i
    INNER JOIN Reservations r ON i.ResID = r.ResID
    WHERE r.CustomerID = @CustomerID
      AND i.PaymentStatus = 'Paid';

    RETURN ISNULL(@TotalSpent, 0.00);
END;
GO

-- Example usage:
-- SELECT dbo.fn_GetCustomerTotalSpent(1) AS TotalRevenueFromCustomer;

-- ------------------------------------------------------------
-- Scalar Function: Estimate stay cost for quoting guests
-- ------------------------------------------------------------
CREATE FUNCTION fn_EstimateStayCost
(
    @TypeID INT,
    @NumberOfNights INT
)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @BasePrice DECIMAL(10, 2);
    DECLARE @TotalCost DECIMAL(10, 2);

    SELECT @BasePrice = BasePrice
    FROM Room_Types
    WHERE TypeID = @TypeID;

    SET @TotalCost = @BasePrice * @NumberOfNights;

    RETURN ISNULL(@TotalCost, 0.00);
END;
GO

-- Example usage:
-- SELECT dbo.fn_EstimateStayCost(3, 3) AS EstimatedBill;

-- ------------------------------------------------------------
-- Table-Valued Function: Available rooms by room type
-- ------------------------------------------------------------
CREATE FUNCTION fn_GetAvailableRoomsByType
(
    @TypeName VARCHAR(50)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        r.RoomNumber,
        rt.BasePrice,
        r.Status
    FROM Rooms r
    INNER JOIN Room_Types rt ON r.TypeID = rt.TypeID
    WHERE rt.TypeName = @TypeName
      AND r.Status = 'Available'
);
GO

-- Example usage:
-- SELECT * FROM fn_GetAvailableRoomsByType('Standard Double');
