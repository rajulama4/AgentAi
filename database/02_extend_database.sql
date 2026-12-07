/* =====================================================================
   LESSON 1b — Extend AutoAgentDb to answer more customer questions
   Run after 01_create_database.sql
   ===================================================================== */
USE AutoAgentDb;
GO

/* ---------- Delivery time + included servicing, per model ---------- */
ALTER TABLE dbo.CarModels ADD
    LeadTimeWeeks            INT NOT NULL CONSTRAINT DF_CarModels_Lead DEFAULT 6,   -- factory order wait
    FreeServiceMonths        INT NOT NULL CONSTRAINT DF_CarModels_FreeSvc DEFAULT 24;
GO

UPDATE dbo.CarModels SET LeadTimeWeeks = 4,  FreeServiceMonths = 24 WHERE ModelName = 'Breeze';
UPDATE dbo.CarModels SET LeadTimeWeeks = 8,  FreeServiceMonths = 24 WHERE ModelName = 'Summit';
UPDATE dbo.CarModels SET LeadTimeWeeks = 12, FreeServiceMonths = 36 WHERE ModelName = 'Volt-X';
UPDATE dbo.CarModels SET LeadTimeWeeks = 6,  FreeServiceMonths = 24 WHERE ModelName = 'Ridge';
GO

/* ---------- Financing offers (structured -> agent can calculate) ---------- */
CREATE TABLE dbo.FinancingOffers (
    OfferId          INT IDENTITY(1,1) PRIMARY KEY,
    ModelId          INT           NULL REFERENCES dbo.CarModels(ModelId), -- NULL = applies to all models
    TermMonths       INT           NOT NULL,
    AprPercent       DECIMAL(5,2)  NOT NULL,
    MinDownPercent   DECIMAL(5,2)  NOT NULL,
    MinCreditScore   INT           NOT NULL,
    ValidUntil       DATE          NOT NULL
);

INSERT INTO dbo.FinancingOffers (ModelId, TermMonths, AprPercent, MinDownPercent, MinCreditScore, ValidUntil) VALUES
(NULL, 36, 5.49, 10.00, 680, '2026-12-31'),
(NULL, 60, 6.29, 10.00, 680, '2026-12-31'),
(NULL, 72, 7.19, 15.00, 640, '2026-12-31'),
(3,    60, 2.99, 10.00, 700, '2026-12-31');   -- special EV promo on Volt-X

/* ---------- Parts inventory ---------- */
CREATE TABLE dbo.Parts (
    PartId           INT IDENTITY(1,1) PRIMARY KEY,
    PartNumber       NVARCHAR(30)  NOT NULL UNIQUE,
    PartName         NVARCHAR(100) NOT NULL,
    ModelId          INT           NULL REFERENCES dbo.CarModels(ModelId), -- NULL = fits all
    Price            DECIMAL(10,2) NOT NULL,
    QtyInStock       INT           NOT NULL,
    RestockDays      INT           NOT NULL   -- days to arrive if out of stock
);

INSERT INTO dbo.Parts (PartNumber, PartName, ModelId, Price, QtyInStock, RestockDays) VALUES
('LK-OF-100', 'Oil filter',               NULL, 14.99, 120, 3),
('LK-CF-200', 'Cabin air filter',         NULL, 29.99,  45, 3),
('LK-BP-BRZ', 'Front brake pads - Breeze',   1, 89.00,  10, 5),
('LK-BP-SMT', 'Front brake pads - Summit',   2, 112.00,  0, 7),
('LK-CH-VLX', 'Home charging cable - Volt-X',3, 349.00,  4, 10),
('LK-WB-RDG', 'Wiper blades - Ridge',        4, 32.00,  25, 3);

/* ---------- Store policies (text -> later becomes RAG in Lesson 9) ---------- */
CREATE TABLE dbo.StorePolicies (
    PolicyId         INT IDENTITY(1,1) PRIMARY KEY,
    Topic            NVARCHAR(50)  NOT NULL UNIQUE,  -- short key the agent can look up
    PolicyText       NVARCHAR(1000) NOT NULL
);

INSERT INTO dbo.StorePolicies (Topic, PolicyText) VALUES
('insurance',  'Customers may use any licensed third-party insurance provider. Proof of insurance is required before the car leaves the lot. We can also give quotes from partner insurers on request.'),
('financing',  'Financing is available through Lakeshore Financial. Minimum down payment is 10% for most offers. Final APR depends on credit approval. Cash and outside bank loans are also accepted.'),
('delivery',   'Cars in stock can be delivered within 3-5 business days after paperwork is complete. Factory orders take the model''s lead time. Free home delivery within 50 miles.'),
('servicing',  'Every new car includes free scheduled maintenance for the period listed for its model (24 or 36 months), covering oil changes, rotations, inspections and filters. Wear items like brakes and tires are not included.'),
('warranty',   'New cars carry a 3-year/36,000-mile bumper-to-bumper warranty and a 5-year/60,000-mile powertrain warranty.'),
('test_drive', 'Test drives are free and can be booked online or by phone, Monday to Saturday, 9am-6pm.');
GO

/* ---------- Your practice: answer "what sizes of car do you have?" ---------- */
SELECT Seats, STRING_AGG(ModelName + ' (' + BodyType + ')', ', ') AS Models
FROM dbo.CarModels
GROUP BY Seats
ORDER BY Seats;
