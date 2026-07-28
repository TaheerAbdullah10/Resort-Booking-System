-- ============================================================
-- Resort Booking System — Triggers
-- ============================================================

-- ------------------------------------------------------------
-- Automatically free a room when its reservation is completed/cancelled
-- ------------------------------------------------------------
CREATE TRIGGER trg_AutoFreeRoom
ON Reservations
AFTER UPDATE
AS
BEGIN
    UPDATE Rooms
    SET Status = 'Available',
        ResID = NULL
    FROM Rooms r
    INNER JOIN inserted i ON r.ResID = i.ResID
    WHERE i.BookingStatus IN ('Completed', 'Cancelled');
END;
GO

-- ------------------------------------------------------------
-- Archive deleted reservations into a log table
-- ------------------------------------------------------------
CREATE TRIGGER trg_LogDeletedReservation
ON Reservations
AFTER DELETE
AS
BEGIN
    INSERT INTO Reservations_Log (ResID, CustomerID, CheckInDate, DeletedByUser)
    SELECT
        d.ResID,
        d.CustomerID,
        d.CheckInDate,
        SYSTEM_USER
    FROM deleted d;

    PRINT 'Reservation deleted and archived to Log.';
END;
GO

-- Example:
-- DELETE FROM Reservations WHERE ResID = 15;
-- SELECT * FROM Reservations_Log;

-- ------------------------------------------------------------
-- Track staff salary changes in a history log
-- ------------------------------------------------------------
CREATE TRIGGER trg_TrackSalaryChanges
ON Staff
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(Salary)
    BEGIN
        INSERT INTO Staff_Log (StaffID, OldSalary, NewSalary, ChangeDate)
        SELECT
            d.StaffID,
            d.Salary,
            i.Salary,
            GETDATE()
        FROM deleted d
        INNER JOIN inserted i ON d.StaffID = i.StaffID
        WHERE d.Salary != i.Salary;

        PRINT 'Salary update detected. Change logged to Staff_Log.';
    END
END;
GO

-- Example:
-- UPDATE Staff SET Salary = 65000.00 WHERE StaffID = 3;
-- SELECT * FROM Staff_Log;
