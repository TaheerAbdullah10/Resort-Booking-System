-- ============================================================
-- Resort Booking System — Database Schema & Sample Data
-- ============================================================

CREATE DATABASE ResortBookingDB;
USE ResortBookingDB;

-- ============================================================
-- CORE TABLES
-- ============================================================

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    CustomerName VARCHAR(50) NOT NULL,
    CustomerPhone VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    CNIC VARCHAR(50) NOT NULL,
    CustomerAddress VARCHAR(255),
    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Phone UNIQUE (CustomerPhone),
    CONSTRAINT UQ_Customers_CNIC UNIQUE (CNIC)
);

CREATE TABLE Staff (
    StaffID INT IDENTITY(1,1) NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50),
    Salary DECIMAL(10, 2),
    Email VARCHAR(100),
    CONSTRAINT PK_Staff PRIMARY KEY (StaffID),
    CONSTRAINT CK_Staff_Role CHECK (Role IN ('Manager', 'Receptionist', 'Housekeeping', 'Concierge', 'Chef')),
    CONSTRAINT CK_Staff_Salary CHECK (Salary > 0)
);

CREATE TABLE Room_Types (
    TypeID INT IDENTITY(1,1) NOT NULL,
    TypeName VARCHAR(50) NOT NULL,
    BasePrice DECIMAL(10, 2) NOT NULL,
    MaxCapacity INT,
    CONSTRAINT PK_RoomTypes PRIMARY KEY (TypeID),
    CONSTRAINT CK_RoomTypes_Capacity CHECK (MaxCapacity > 0)
);

CREATE TABLE Facilities (
    FacilityID INT IDENTITY(1,1) NOT NULL,
    FacilityName VARCHAR(50) NOT NULL,
    HourlyRate DECIMAL(10, 2) CONSTRAINT DF_Facilities_Rate DEFAULT 0.00,
    CONSTRAINT PK_Facilities PRIMARY KEY (FacilityID)
);

CREATE TABLE Menu_Items (
    ItemID INT IDENTITY(1,1) NOT NULL,
    ItemName VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    Price DECIMAL(10, 2) NOT NULL,
    CONSTRAINT PK_MenuItems PRIMARY KEY (ItemID),
    CONSTRAINT CK_Menu_Price CHECK (Price > 0)
);

-- ============================================================
-- DEPENDENT TABLES
-- ============================================================

CREATE TABLE Reservations (
    ResID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT,
    CheckInDate DATETIME NOT NULL,
    CheckOutDate DATETIME NOT NULL,
    BookingStatus VARCHAR(20) CONSTRAINT DF_Reservations_Status DEFAULT 'Confirmed',
    CONSTRAINT PK_Reservations PRIMARY KEY (ResID),
    CONSTRAINT FK_Reservations_Customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    CONSTRAINT CK_Reservations_Status CHECK (BookingStatus IN ('Confirmed', 'Completed', 'Cancelled')),
    CONSTRAINT CK_Reservations_Dates CHECK (CheckOutDate > CheckInDate)
);

CREATE TABLE Rooms (
    RoomID INT IDENTITY(100,1) NOT NULL,
    RoomNumber VARCHAR(10) NOT NULL,
    TypeID INT,
    StaffID INT,
    ResID INT,
    Status VARCHAR(20) CONSTRAINT DF_Rooms_Status DEFAULT 'Available',
    CONSTRAINT PK_Rooms PRIMARY KEY (RoomID),
    CONSTRAINT FK_Rooms_Type FOREIGN KEY (TypeID) REFERENCES Room_Types(TypeID),
    CONSTRAINT FK_Rooms_Staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID),
    CONSTRAINT FK_Rooms_Res FOREIGN KEY (ResID) REFERENCES Reservations(ResID),
    CONSTRAINT UQ_Rooms_Number UNIQUE (RoomNumber),
    CONSTRAINT CK_Rooms_Status CHECK (Status IN ('Available', 'Occupied'))
);

CREATE TABLE Invoices (
    InvoiceID INT IDENTITY(1,1) NOT NULL,
    ResID INT,
    IssueDate DATETIME CONSTRAINT DF_Invoices_Date DEFAULT GETDATE(),
    TotalAmount DECIMAL(10, 2) CONSTRAINT DF_Invoices_Amount DEFAULT 0.00,
    PaymentStatus VARCHAR(20) CONSTRAINT DF_Invoices_Status DEFAULT 'Pending',
    CONSTRAINT PK_Invoices PRIMARY KEY (InvoiceID),
    CONSTRAINT FK_Invoices_Res FOREIGN KEY (ResID) REFERENCES Reservations(ResID),
    CONSTRAINT UQ_Invoices_ResID UNIQUE (ResID),
    CONSTRAINT CK_Invoices_Status CHECK (PaymentStatus IN ('Pending', 'Paid'))
);

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) NOT NULL,
    InvoiceID INT,
    PaymentDate DATETIME CONSTRAINT DF_Payments_Date DEFAULT GETDATE(),
    Amount DECIMAL(10, 2),
    PaymentMethod VARCHAR(50),
    CONSTRAINT PK_Payments PRIMARY KEY (PaymentID),
    CONSTRAINT FK_Payments_Invoice FOREIGN KEY (InvoiceID) REFERENCES Invoices(InvoiceID),
    CONSTRAINT UQ_Payments_InvoiceID UNIQUE (InvoiceID),
    CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN ('Cash', 'Credit Card', 'Online Transfer'))
);

-- ============================================================
-- BRIDGE TABLES (Many-to-Many Relationships)
-- ============================================================

-- Which staff handled which booking
CREATE TABLE Res_Staff (
    BridgeID INT IDENTITY(1,1) NOT NULL,
    ResID INT,
    StaffID INT,
    CONSTRAINT PK_ResStaff PRIMARY KEY (BridgeID),
    CONSTRAINT FK_ResStaff_Res FOREIGN KEY (ResID) REFERENCES Reservations(ResID) ON DELETE CASCADE,
    CONSTRAINT FK_ResStaff_Staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

-- Facility usage logs
CREATE TABLE Res_Fac (
    UsageID INT IDENTITY(1,1) NOT NULL,
    ResID INT,
    FacilityID INT,
    UsageDate DATETIME CONSTRAINT DF_ResFac_Date DEFAULT GETDATE(),
    HoursUsed INT,
    CONSTRAINT PK_ResFac PRIMARY KEY (UsageID),
    CONSTRAINT FK_ResFac_Res FOREIGN KEY (ResID) REFERENCES Reservations(ResID) ON DELETE CASCADE,
    CONSTRAINT FK_ResFac_Facility FOREIGN KEY (FacilityID) REFERENCES Facilities(FacilityID),
    CONSTRAINT CK_ResFac_Hours CHECK (HoursUsed > 0)
);

-- Food orders
CREATE TABLE Res_Menu (
    OrderID INT IDENTITY(1,1) NOT NULL,
    ResID INT,
    ItemID INT,
    Quantity INT,
    OrderDate DATETIME CONSTRAINT DF_ResMenu_Date DEFAULT GETDATE(),
    CONSTRAINT PK_ResMenu PRIMARY KEY (OrderID),
    CONSTRAINT FK_ResMenu_Res FOREIGN KEY (ResID) REFERENCES Reservations(ResID) ON DELETE CASCADE,
    CONSTRAINT FK_ResMenu_Item FOREIGN KEY (ItemID) REFERENCES Menu_Items(ItemID),
    CONSTRAINT CK_ResMenu_Qty CHECK (Quantity > 0)
);

-- ============================================================
-- AUDIT / LOG TABLES
-- ============================================================

CREATE TABLE Reservations_Log (
    LogID INT IDENTITY(1,1) NOT NULL,
    ResID INT,
    CustomerID INT,
    CheckInDate DATETIME,
    DeletedDate DATETIME CONSTRAINT DF_ResLog_Date DEFAULT GETDATE(),
    DeletedByUser VARCHAR(100),
    CONSTRAINT PK_ResLog PRIMARY KEY (LogID)
);

CREATE TABLE Staff_Log (
    LogID INT IDENTITY(1,1) NOT NULL,
    StaffID INT,
    OldSalary DECIMAL(10, 2),
    NewSalary DECIMAL(10, 2),
    ChangeDate DATETIME CONSTRAINT DF_StaffLog_Date DEFAULT GETDATE(),
    CONSTRAINT PK_StaffLog PRIMARY KEY (LogID)
);

-- ============================================================
-- SAMPLE DATA (dummy/fictional records for demo purposes)
-- ============================================================

INSERT INTO Customers (CustomerName, CustomerPhone, Email, CNIC, CustomerAddress) VALUES
('Sample Guest 1', '0300-1000001', 'guest1@example.com', '42101-1111111-1', 'Sample Address 1'),
('Sample Guest 2', '0321-1000002', 'guest2@example.com', '42101-1111111-2', 'Sample Address 2'),
('Sample Guest 3', '0333-1000003', 'guest3@example.com', '42101-1111111-3', 'Sample Address 3');
-- (Full dataset trimmed for repo brevity — see original coursework for the complete 15-row dataset)

INSERT INTO Staff (FullName, Role, Salary, Email) VALUES
('Sample Manager', 'Manager', 120000.00, 'manager@resort.com'),
('Sample Receptionist', 'Receptionist', 60000.00, 'reception@resort.com'),
('Sample Housekeeper', 'Housekeeping', 35000.00, 'housekeeping@resort.com');

INSERT INTO Room_Types (TypeName, BasePrice, MaxCapacity) VALUES
('Standard Single', 6000.00, 1),
('Standard Double', 9000.00, 2),
('Executive Suite', 30000.00, 4);

INSERT INTO Facilities (FacilityName, HourlyRate) VALUES
('Swimming Pool', 500.00),
('Executive Gym', 800.00),
('Luxury Spa', 2500.00);

INSERT INTO Menu_Items (ItemName, Category, Price) VALUES
('Chicken Biryani', 'Main Course', 750.00),
('Club Sandwich', 'Main Course', 850.00),
('Mineral Water (L)', 'Drinks', 150.00);

-- ============================================================
-- ALTER STATEMENTS (demonstrating schema evolution)
-- ============================================================

-- ALTER TABLE Customers DROP COLUMN TemporaryData;
-- ALTER TABLE Staff ADD Email VARCHAR(100);
-- ALTER TABLE Room_Types ALTER COLUMN TypeName VARCHAR(50) NOT NULL;
-- ALTER TABLE Facilities DROP CONSTRAINT CK_Bad_Constraint;
-- ALTER TABLE Menu_Items ADD CONSTRAINT CK_Menu_Price CHECK (Price > 0);
-- EXEC sp_rename 'Customers.Phone', 'CustomerPhone', 'COLUMN';
