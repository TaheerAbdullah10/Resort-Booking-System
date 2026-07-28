-- ============================================================
-- Resort Booking System — Stored Procedures
-- ============================================================

-- ------------------------------------------------------------
-- Update reservation status, blocking completion until invoice is paid
-- ------------------------------------------------------------
CREATE PROCEDURE sp_UpdateReservationStatus
    @ResID INT,
    @Status VARCHAR(20)
AS
BEGIN
    IF @Status = 'Completed'
    BEGIN
        IF NOT EXISTS (
            SELECT 1 FROM Invoices
            WHERE ResID = @ResID AND PaymentStatus = 'Paid'
        )
        BEGIN
            PRINT 'Action Denied: Cannot complete reservation #' + CAST(@ResID AS VARCHAR);
            PRINT 'Reason: Invoice is Pending or does not exist. Please settle the bill first.';
            RETURN;
        END
    END

    UPDATE Reservations
    SET BookingStatus = @Status
    WHERE ResID = @ResID;

    PRINT 'Success: Reservation #' + CAST(@ResID AS VARCHAR) + ' updated to ' + @Status + '.';
END;
GO

-- Example: EXEC sp_UpdateReservationStatus 5, 'Completed';

-- ------------------------------------------------------------
-- Generate an invoice by summing room, food, and facility costs
-- ------------------------------------------------------------
CREATE PROCEDURE sp_GenerateInvoice
    @ResID INT
AS
BEGIN
    DECLARE @RoomTotal DECIMAL(10,2) = 0.00;
    DECLARE @FoodTotal DECIMAL(10,2) = 0.00;
    DECLARE @FacilityTotal DECIMAL(10,2) = 0.00;
    DECLARE @GrandTotal DECIMAL(10,2) = 0.00;
    DECLARE @Nights INT;

    SELECT @Nights = DATEDIFF(DAY, CheckInDate, CheckOutDate)
    FROM Reservations
    WHERE ResID = @ResID;

    IF @Nights = 0 SET @Nights = 1;

    SELECT @RoomTotal = ISNULL(SUM(rt.BasePrice * @Nights), 0)
    FROM Rooms r
    JOIN Room_Types rt ON r.TypeID = rt.TypeID
    WHERE r.ResID = @ResID;

    SELECT @FoodTotal = ISNULL(SUM(m.Price * rm.Quantity), 0)
    FROM Res_Menu rm
    JOIN Menu_Items m ON rm.ItemID = m.ItemID
    WHERE rm.ResID = @ResID;

    SELECT @FacilityTotal = ISNULL(SUM(f.HourlyRate * rf.HoursUsed), 0)
    FROM Res_Fac rf
    JOIN Facilities f ON rf.FacilityID = f.FacilityID
    WHERE rf.ResID = @ResID;

    SET @GrandTotal = @RoomTotal + @FoodTotal + @FacilityTotal;

    INSERT INTO Invoices (ResID, IssueDate, TotalAmount, PaymentStatus)
    VALUES (@ResID, GETDATE(), @GrandTotal, 'Pending');

    PRINT '---------------------------------';
    PRINT 'Invoice Generated for Res ID: ' + CAST(@ResID AS VARCHAR);
    PRINT 'Room Charges: ' + CAST(@RoomTotal AS VARCHAR);
    PRINT 'Food Charges: ' + CAST(@FoodTotal AS VARCHAR);
    PRINT 'Facility Charges: ' + CAST(@FacilityTotal AS VARCHAR);
    PRINT 'GRAND TOTAL: ' + CAST(@GrandTotal AS VARCHAR);
    PRINT '---------------------------------';
END;
GO

-- Example: EXEC sp_GenerateInvoice 5;

-- ------------------------------------------------------------
-- Process a payment against an invoice, using a transaction
-- ------------------------------------------------------------
CREATE PROCEDURE sp_ProcessPayment
    @TargetInvoiceID INT,
    @PaymentMethod VARCHAR(50)
AS
BEGIN
    DECLARE @AmountToPay DECIMAL(10,2);
    DECLARE @CurrentStatus VARCHAR(20);

    SELECT
        @AmountToPay = TotalAmount,
        @CurrentStatus = PaymentStatus
    FROM Invoices
    WHERE InvoiceID = @TargetInvoiceID;

    IF @AmountToPay IS NULL
    BEGIN
        PRINT 'Error: Invoice ID ' + CAST(@TargetInvoiceID AS VARCHAR) + ' not found.';
        RETURN;
    END

    IF @CurrentStatus = 'Paid'
    BEGIN
        PRINT 'Error: Invoice #' + CAST(@TargetInvoiceID AS VARCHAR) + ' is already marked as PAID.';
        RETURN;
    END

    BEGIN TRANSACTION;
    BEGIN TRY
        INSERT INTO Payments (InvoiceID, PaymentDate, Amount, PaymentMethod)
        VALUES (@TargetInvoiceID, GETDATE(), @AmountToPay, @PaymentMethod);

        UPDATE Invoices
        SET PaymentStatus = 'Paid'
        WHERE InvoiceID = @TargetInvoiceID;

        COMMIT TRANSACTION;
        PRINT 'Success! Payment of ' + CAST(@AmountToPay AS VARCHAR) + ' received via ' + @PaymentMethod;
        PRINT 'Invoice #' + CAST(@TargetInvoiceID AS VARCHAR) + ' is now marked as Paid.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Transaction Failed: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Example: EXEC sp_ProcessPayment 2, 'Cash';

-- ------------------------------------------------------------
-- Create a reservation, checking room availability first
-- ------------------------------------------------------------
CREATE PROCEDURE sp_CreateReservation_Simple
    @CustomerID INT,
    @RoomNumber VARCHAR(10),
    @CheckInDate DATETIME,
    @CheckOutDate DATETIME
AS
BEGIN
    DECLARE @NewResID INT;
    DECLARE @CurrentStatus VARCHAR(20);

    SELECT @CurrentStatus = Status
    FROM Rooms
    WHERE RoomNumber = @RoomNumber;

    IF @CurrentStatus IS NULL
    BEGIN
        PRINT 'Error: Room ' + @RoomNumber + ' does not exist.';
        RETURN;
    END

    IF @CurrentStatus = 'Occupied'
    BEGIN
        PRINT 'Error: Room ' + @RoomNumber + ' is already Occupied.';
        RETURN;
    END

    INSERT INTO Reservations (CustomerID, CheckInDate, CheckOutDate, BookingStatus)
    VALUES (@CustomerID, @CheckInDate, @CheckOutDate, 'Confirmed');

    SELECT @NewResID = MAX(ResID) FROM Reservations;

    UPDATE Rooms
    SET Status = 'Occupied',
        ResID = @NewResID
    WHERE RoomNumber = @RoomNumber;

    PRINT 'Success: Reservation #' + CAST(@NewResID AS VARCHAR) + ' created for Room ' + @RoomNumber;
END;
GO

-- Example:
-- EXEC sp_CreateReservation_Simple
--     @CustomerID = 2,
--     @RoomNumber = '102',
--     @CheckInDate = '2025-12-28',
--     @CheckOutDate = '2025-12-30';
