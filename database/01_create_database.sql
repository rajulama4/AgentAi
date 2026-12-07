/* =====================================================================
   LESSON 1 — AutoAgent database (SQL Server)
   Fictional car maker + dealership: "Lakeshore Motors"
   Run this whole script in SSMS or Azure Data Studio.
   ===================================================================== */

IF DB_ID('AutoAgentDb') IS NULL
    CREATE DATABASE AutoAgentDb;
GO
USE AutoAgentDb;
GO

/* ---------- 1. Car models the company PRODUCES ---------- */
CREATE TABLE dbo.CarModels (
    ModelId        INT IDENTITY(1,1) PRIMARY KEY,
    ModelName      NVARCHAR(50)  NOT NULL,          -- e.g. 'Breeze'
    ModelYear      INT           NOT NULL,
    BodyType       NVARCHAR(30)  NOT NULL,          -- Sedan, SUV, Truck...
    FuelType       NVARCHAR(20)  NOT NULL,          -- Gas, Hybrid, Electric
    Engine         NVARCHAR(50)  NULL,
    Transmission   NVARCHAR(30)  NULL,
    Seats          INT           NOT NULL,
    RangeOrMpg     NVARCHAR(30)  NULL,              -- '310 mi range' or '34 mpg'
    BasePrice      DECIMAL(10,2) NOT NULL,
    Description    NVARCHAR(500) NULL
);

/* ---------- 2. Physical cars on the lot (SELLING) ---------- */
CREATE TABLE dbo.Inventory (
    VehicleId      INT IDENTITY(1,1) PRIMARY KEY,
    VIN            CHAR(17)      NOT NULL UNIQUE,
    ModelId        INT           NOT NULL REFERENCES dbo.CarModels(ModelId),
    Color          NVARCHAR(30)  NOT NULL,
    Trim           NVARCHAR(30)  NOT NULL,          -- Base, Sport, Limited
    Mileage        INT           NOT NULL DEFAULT 0,
    Condition      NVARCHAR(10)  NOT NULL CHECK (Condition IN ('New','Used')),
    ListPrice      DECIMAL(10,2) NOT NULL,
    Status         NVARCHAR(15)  NOT NULL DEFAULT 'Available'
                   CHECK (Status IN ('Available','Reserved','Sold'))
);

/* ---------- 3. Customers ---------- */
CREATE TABLE dbo.Customers (
    CustomerId     INT IDENTITY(1,1) PRIMARY KEY,
    FirstName      NVARCHAR(50)  NOT NULL,
    LastName       NVARCHAR(50)  NOT NULL,
    Phone          NVARCHAR(20)  NOT NULL UNIQUE,   -- used to recognize callers
    Email          NVARCHAR(100) NULL,
    CreatedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

/* ---------- 4. Sales: which customer owns which car ---------- */
CREATE TABLE dbo.Sales (
    SaleId         INT IDENTITY(1,1) PRIMARY KEY,
    VehicleId      INT           NOT NULL UNIQUE REFERENCES dbo.Inventory(VehicleId),
    CustomerId     INT           NOT NULL REFERENCES dbo.Customers(CustomerId),
    SaleDate       DATE          NOT NULL,
    SalePrice      DECIMAL(10,2) NOT NULL,
    WarrantyEnds   DATE          NULL
);

/* ---------- 5. Service history for sold cars ---------- */
CREATE TABLE dbo.ServiceRecords (
    ServiceId      INT IDENTITY(1,1) PRIMARY KEY,
    VehicleId      INT           NOT NULL REFERENCES dbo.Inventory(VehicleId),
    ServiceDate    DATE          NOT NULL,
    Work           NVARCHAR(200) NOT NULL,
    Cost           DECIMAL(10,2) NOT NULL
);

/* ---------- 6. Conversations the AI agent has (chat + phone) ---------- */
CREATE TABLE dbo.Conversations (
    ConversationId UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    CustomerId     INT           NULL REFERENCES dbo.Customers(CustomerId),
    Channel        NVARCHAR(10)  NOT NULL CHECK (Channel IN ('Chat','Phone')),
    CallerPhone    NVARCHAR(20)  NULL,
    StartedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
    EndedAt        DATETIME2     NULL
);

CREATE TABLE dbo.Messages (
    MessageId      BIGINT IDENTITY(1,1) PRIMARY KEY,
    ConversationId UNIQUEIDENTIFIER NOT NULL REFERENCES dbo.Conversations(ConversationId),
    Role           NVARCHAR(10)  NOT NULL CHECK (Role IN ('user','assistant','tool')),
    Content        NVARCHAR(MAX) NOT NULL,
    CreatedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

/* =====================================================================
   SEED DATA
   ===================================================================== */
INSERT INTO dbo.CarModels (ModelName, ModelYear, BodyType, FuelType, Engine, Transmission, Seats, RangeOrMpg, BasePrice, Description) VALUES
('Breeze',   2026, 'Sedan',  'Hybrid',   '2.0L 4-cyl hybrid', 'eCVT',      5, '48 mpg',       28500, 'Efficient compact sedan for daily commuting.'),
('Summit',   2026, 'SUV',    'Gas',      '2.5L turbo 4-cyl',  '8-speed AT',7, '27 mpg',       41200, 'Three-row family SUV with AWD standard.'),
('Volt-X',   2026, 'SUV',    'Electric', 'Dual motor AWD',    'Single-speed', 5, '310 mi range', 52900, 'Electric crossover with fast charging.'),
('Ridge',    2025, 'Truck',  'Gas',      '3.5L V6',           '10-speed AT',5, '21 mpg',       46800, 'Mid-size pickup, 7,500 lb towing.');

INSERT INTO dbo.Inventory (VIN, ModelId, Color, Trim, Mileage, Condition, ListPrice, Status) VALUES
('1LKBRZ26A00000001', 1, 'Pearl White', 'Base',    0,     'New',  28500, 'Available'),
('1LKBRZ26A00000002', 1, 'Ocean Blue',  'Sport',   0,     'New',  31200, 'Available'),
('1LKSMT26A00000003', 2, 'Graphite',    'Limited', 0,     'New',  48900, 'Available'),
('1LKVLX26A00000004', 3, 'Red',         'Base',    0,     'New',  52900, 'Reserved'),
('1LKRDG25A00000005', 4, 'Black',       'Sport',   12400, 'Used', 39500, 'Available'),
('1LKSMT26A00000006', 2, 'Silver',      'Base',    0,     'New',  41200, 'Sold'),
('1LKVLX26A00000007', 3, 'White',       'Long Range', 0,  'New',  57400, 'Sold');

INSERT INTO dbo.Customers (FirstName, LastName, Phone, Email) VALUES
('Anita', 'Sharma',  '+16165550101', 'anita@example.com'),
('Mark',  'Johnson', '+16165550102', 'mark@example.com');

INSERT INTO dbo.Sales (VehicleId, CustomerId, SaleDate, SalePrice, WarrantyEnds) VALUES
(6, 1, '2026-03-14', 40100, '2029-03-14'),
(7, 2, '2026-07-02', 55900, '2029-07-02');

INSERT INTO dbo.ServiceRecords (VehicleId, ServiceDate, Work, Cost) VALUES
(6, '2026-09-10', 'Oil change and tire rotation', 89.99),
(7, '2026-10-05', 'Software update, cabin filter',  45.00);
GO

/* Quick check — should list Anita's Summit with its service history */
SELECT c.FirstName, m.ModelName, i.VIN, s.SalePrice, s.WarrantyEnds, r.ServiceDate, r.Work
FROM dbo.Customers c
JOIN dbo.Sales s          ON s.CustomerId = c.CustomerId
JOIN dbo.Inventory i      ON i.VehicleId  = s.VehicleId
JOIN dbo.CarModels m      ON m.ModelId    = i.ModelId
LEFT JOIN dbo.ServiceRecords r ON r.VehicleId = i.VehicleId
WHERE c.Phone = '+16165550101';
